//
// Copyright (C) 2021-2027 The LineageOS Project
// SPDX-License-Identifier: Apache-2.0
//
// Offline charging & recovery LED indicator daemon for ASUS ZenFone 4 Max (X00I).
// Supports RG dual-color hardware (PMI8950 CHG_LED red + MPP2 PWM green) with
// software blink fallback for channels without a hardware blink/breath sysfs node.
//

#include <fcntl.h>
#include <stdarg.h>
#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

#if defined(__ANDROID_RECOVERY__)
#define UPDATE_INTERVAL_SEC 5
#else
#define UPDATE_INTERVAL_SEC 15
#endif

#define SW_BLINK_HALF_PERIOD_US 600000

#define BAT_CAPACITY_PATH "/sys/class/power_supply/battery/capacity"
#define USB_CURRENT_MAX_PATH "/sys/class/power_supply/usb/current_max"
#define USB_ONLINE_PATH "/sys/class/power_supply/usb/online"

#define LED_PATH(led, file) "/sys/class/leds/" led "/" file

enum led_types {
    LED_UNKNOWN = 0,
    WHITE,
    RED,
    GREEN,
    BLUE,
    LED_STANDARD_TYPES_MAX,
    CYAN,    // blue+green
    PINK,    // blue+red
    YELLOW,  // red+green (orange/amber on X00I)
    LED_ALL_TYPES_MAX
};

enum led_states {
    LED_STATE_OFF = 0,
    LED_STATE_BREATH,
    LED_STATE_BRIGHTNESS,
};

static const char led_blink_paths[LED_STANDARD_TYPES_MAX][64] = {
    [WHITE] = LED_PATH("white", "blink"),
    [RED] = LED_PATH("red", "blink"),
    [GREEN] = LED_PATH("green", "blink"),
    [BLUE] = LED_PATH("blue", "blink"),
};

static const char led_breath_paths[LED_STANDARD_TYPES_MAX][64] = {
    [WHITE] = LED_PATH("white", "breath"),
    [RED] = LED_PATH("red", "breath"),
    [GREEN] = LED_PATH("green", "breath"),
    [BLUE] = LED_PATH("blue", "breath"),
};

static const char led_brightness_paths[LED_STANDARD_TYPES_MAX][64] = {
    [WHITE] = LED_PATH("white", "brightness"),
    [RED] = LED_PATH("red", "brightness"),
    [GREEN] = LED_PATH("green", "brightness"),
    [BLUE] = LED_PATH("blue", "brightness"),
};

static const char led_max_brightness_paths[LED_STANDARD_TYPES_MAX][64] = {
    [WHITE] = LED_PATH("white", "max_brightness"),
    [RED] = LED_PATH("red", "max_brightness"),
    [GREEN] = LED_PATH("green", "max_brightness"),
    [BLUE] = LED_PATH("blue", "max_brightness"),
};

static int kmsg_fd = -1;

static void klog_write(int level, const char* fmt, ...) {
    char buf[256];
    va_list ap;
    int n;

    if (kmsg_fd < 0) return;

    n = snprintf(buf, sizeof(buf), "<%d>charger_led: ", level);
    if (n < 0 || (size_t)n >= sizeof(buf)) return;

    va_start(ap, fmt);
    vsnprintf(buf + n, sizeof(buf) - (size_t)n, fmt, ap);
    va_end(ap);

    ssize_t ret = write(kmsg_fd, buf, strlen(buf));
    (void)ret;
}

#define LOG_ERROR(fmt, ...) klog_write(3, fmt, ##__VA_ARGS__)
#define LOG_INFO(fmt, ...) klog_write(6, fmt, ##__VA_ARGS__)

// Per-channel capabilities
static bool led_present[LED_STANDARD_TYPES_MAX] = {false};
static bool led_has_hw_blink[LED_STANDARD_TYPES_MAX] = {false};
static bool led_use_blink_node[LED_STANDARD_TYPES_MAX] = {false};

// Settings & state
static float led_brightness_multiplier = 1.0f;
static int bat_capacity = -1;
static int usb_current_max = -1;
#ifndef __ANDROID_RECOVERY__
static int usb_online = -1;
#endif

static struct {
    enum led_types id;
    enum led_states state;
    bool sw_blink_active;
} active_led = {LED_UNKNOWN, LED_STATE_OFF, false};

static bool file_is_writeable(const char* path) {
    int fd = open(path, O_WRONLY);
    if (fd < 0) return false;
    close(fd);
    return true;
}

static bool read_fd_to_int(int fd, int* val) {
    char buf[16];
    ssize_t n;

    if (lseek(fd, 0, SEEK_SET) < 0) return false;
    n = read(fd, buf, sizeof(buf) - 1);
    if (n <= 0) return false;
    buf[n] = '\0';
    *val = atoi(buf);
    return true;
}

static bool read_file_to_int(const char* path, int* val) {
    int fd = open(path, O_RDONLY);
    bool ok;
    if (fd < 0) return false;
    ok = read_fd_to_int(fd, val);
    close(fd);
    return ok;
}

static bool write_int(const char* path, int val) {
    int fd = open(path, O_WRONLY);
    char buffer[16];
    int bytes;
    ssize_t amt;

    if (fd < 0) return false;
    bytes = snprintf(buffer, sizeof(buffer), "%d\n", val);
    amt = write(fd, buffer, (size_t)bytes);
    close(fd);
    return amt >= 0;
}

static bool write_led_hw_blink(enum led_types led_id, bool enable) {
    if (!led_has_hw_blink[led_id]) return false;
    if (led_use_blink_node[led_id])
        return write_int(led_blink_paths[led_id], enable ? 1 : 0);
    return write_int(led_breath_paths[led_id], enable ? 1 : 0);
}

static bool write_led_brightness(enum led_types led_id, int brightness) {
    if (!led_present[led_id]) return false;
    return write_int(led_brightness_paths[led_id], brightness);
}

static int get_scaled_brightness(enum led_types led_id) {
    int max_val = 255;
    int scaled;

    if (!read_file_to_int(led_max_brightness_paths[led_id], &max_val) || max_val <= 0) {
        max_val = 255;
    }
    scaled = (int)(max_val * led_brightness_multiplier);
    if (scaled <= 0) scaled = 1;
    if (scaled > max_val) scaled = max_val;
    return scaled;
}

static void reset_channel(enum led_types led_id) {
    if (!led_present[led_id]) return;
    if (led_has_hw_blink[led_id]) (void)write_led_hw_blink(led_id, false);
    (void)write_led_brightness(led_id, 0);
}

static void reset_all_leds(void) {
    for (int i = 1; i < LED_STANDARD_TYPES_MAX; ++i) {
        reset_channel((enum led_types)i);
    }
}

static bool channel_supports_hw_blink(enum led_types led_id) {
    switch (led_id) {
        case WHITE:
        case RED:
        case GREEN:
        case BLUE:
            return led_has_hw_blink[led_id];
        case CYAN:
            return led_has_hw_blink[BLUE] && led_has_hw_blink[GREEN];
        case PINK:
            return led_has_hw_blink[BLUE] && led_has_hw_blink[RED];
        case YELLOW:
            return led_has_hw_blink[RED] && led_has_hw_blink[GREEN];
        default:
            return false;
    }
}

static bool set_channel_state(enum led_types led_id, enum led_states state) {
    if (!led_present[led_id]) return false;

    switch (state) {
        case LED_STATE_BREATH:
            if (led_has_hw_blink[led_id]) {
                return write_led_hw_blink(led_id, true);
            }
            return write_led_brightness(led_id, get_scaled_brightness(led_id));
        case LED_STATE_BRIGHTNESS:
            if (led_has_hw_blink[led_id]) {
                (void)write_led_hw_blink(led_id, false);
            }
            return write_led_brightness(led_id, get_scaled_brightness(led_id));
        case LED_STATE_OFF:
            reset_channel(led_id);
            return true;
    }
    return false;
}

static bool set_led_state(enum led_types led_id, enum led_states state) {
    switch (led_id) {
        case WHITE:
        case RED:
        case GREEN:
        case BLUE:
            return set_channel_state(led_id, state);
        case CYAN:
            return set_channel_state(BLUE, state) && set_channel_state(GREEN, state);
        case PINK:
            return set_channel_state(BLUE, state) && set_channel_state(RED, state);
        case YELLOW:
            return set_channel_state(RED, state) && set_channel_state(GREEN, state);
        default:
            return false;
    }
}

static void stop_active_led(void) {
    if (active_led.id != LED_UNKNOWN) {
        (void)set_led_state(active_led.id, LED_STATE_OFF);
    }
    active_led.state = LED_STATE_OFF;
    active_led.sw_blink_active = false;
}

static void update_led(enum led_types led_id, enum led_states led_state) {
    if (active_led.id == led_id && active_led.state == led_state) return;

    stop_active_led();
    active_led.id = led_id;
    active_led.state = led_state;

    if (led_state == LED_STATE_BREATH && !channel_supports_hw_blink(led_id)) {
        active_led.sw_blink_active = true;
        (void)set_led_state(led_id, LED_STATE_BRIGHTNESS);
    } else {
        active_led.sw_blink_active = false;
        (void)set_led_state(led_id, led_state);
    }
}

static void update_active_led_brightness(void) {
    if (active_led.id == LED_UNKNOWN) return;
    if (active_led.state == LED_STATE_BRIGHTNESS) {
        (void)set_led_state(active_led.id, LED_STATE_BRIGHTNESS);
    }
}

/* Capacity handlers */

static void handle_battery_capacity_update_rg(void) {
#ifdef __ANDROID_RECOVERY__
    if (bat_capacity <= 20)
        update_led(RED, LED_STATE_BREATH);
    else if (bat_capacity <= 60)
        update_led(YELLOW, LED_STATE_BRIGHTNESS);  // Orange/Amber (Red + Green)
    else if (bat_capacity < 100)
        update_led(GREEN, LED_STATE_BRIGHTNESS);
    else
        update_led(GREEN, LED_STATE_BREATH);
#else
    if (bat_capacity <= 10)
        update_led(RED, LED_STATE_BREATH);         // 0-10%: Red + blink
    else if (bat_capacity <= 30)
        update_led(RED, LED_STATE_BRIGHTNESS);     // 11-30%: Solid Red
    else if (bat_capacity <= 80)
        update_led(YELLOW, LED_STATE_BRIGHTNESS);  // 31-80%: Solid Orange/Amber (Red + Green)
    else if (bat_capacity <= 99)
        update_led(GREEN, LED_STATE_BRIGHTNESS);   // 81-99%: Solid Green
    else
        update_led(GREEN, LED_STATE_BREATH);       // 100%: Green + blink
#endif
}

static void handle_battery_capacity_update_rgb(void) {
    if (bat_capacity <= 10)
        update_led(RED, LED_STATE_BREATH);
    else if (bat_capacity <= 30)
        update_led(RED, LED_STATE_BRIGHTNESS);
    else if (bat_capacity <= 80)
        update_led(BLUE, LED_STATE_BRIGHTNESS);
    else if (bat_capacity <= 99)
        update_led(GREEN, LED_STATE_BRIGHTNESS);
    else
        update_led(GREEN, LED_STATE_BREATH);
}

static enum led_types single_led_id = LED_UNKNOWN;

static void handle_battery_capacity_update_single(void) {
    if (bat_capacity <= 10)
        update_led(single_led_id, LED_STATE_BREATH);
    else if (bat_capacity <= 99)
        update_led(single_led_id, LED_STATE_BRIGHTNESS);
    else
        update_led(single_led_id, LED_STATE_BREATH);
}

static void (*handle_battery_capacity_update_callback)(void) = NULL;

static void handle_usb_current_max_update(void) {
    if (usb_current_max <= 500000)
        led_brightness_multiplier = 0.5f;
    else
        led_brightness_multiplier = 0.9f;

    update_active_led_brightness();
}

static bool detect_led_type(void) {
    for (int i = 1; i < LED_STANDARD_TYPES_MAX; ++i) {
        if (file_is_writeable(led_brightness_paths[i])) {
            led_present[i] = true;
            if (file_is_writeable(led_blink_paths[i])) {
                led_has_hw_blink[i] = true;
                led_use_blink_node[i] = true;
            } else if (file_is_writeable(led_breath_paths[i])) {
                led_has_hw_blink[i] = true;
                led_use_blink_node[i] = false;
            }
        }
    }

    if (led_present[RED] && led_present[GREEN] && led_present[BLUE]) {
        LOG_INFO("Detected RGB LED\n");
        handle_battery_capacity_update_callback = handle_battery_capacity_update_rgb;
        return true;
    }

    if (led_present[RED] && led_present[GREEN]) {
        LOG_INFO("Detected RG dual-color LED (red hw_blink=%d, green hw_blink=%d)\n",
                 led_has_hw_blink[RED], led_has_hw_blink[GREEN]);
        handle_battery_capacity_update_callback = handle_battery_capacity_update_rg;
        return true;
    }

    if (led_present[WHITE]) {
        single_led_id = WHITE;
    } else if (led_present[GREEN]) {
        single_led_id = GREEN;
    } else if (led_present[RED]) {
        single_led_id = RED;
    } else {
        LOG_ERROR("Could not find any writable LED\n");
        return false;
    }

    LOG_INFO("Detected single-color LED (%d)\n", single_led_id);
    handle_battery_capacity_update_callback = handle_battery_capacity_update_single;
    return true;
}

static void sleep_with_sw_blink(int seconds) {
    if (!active_led.sw_blink_active || active_led.id == LED_UNKNOWN) {
        sleep((unsigned int)seconds);
        return;
    }

    int half_cycles = (seconds * 1000000) / SW_BLINK_HALF_PERIOD_US;
    if (half_cycles < 2) half_cycles = 2;

    bool on = true;
    for (int i = 0; i < half_cycles; ++i) {
        (void)set_led_state(active_led.id, on ? LED_STATE_BRIGHTNESS : LED_STATE_OFF);
        on = !on;
        usleep(SW_BLINK_HALF_PERIOD_US);
    }
}

int main(void) {
    bool force_update = true;
    int bat_capacity_new, bat_capacity_fd;
    int usb_current_max_new, usb_current_max_fd;
#ifndef __ANDROID_RECOVERY__
    int usb_online_new, usb_online_fd;
#endif

    kmsg_fd = open("/dev/kmsg", O_WRONLY | O_CLOEXEC);

    if (!detect_led_type()) goto error;

    reset_all_leds();

    bat_capacity_fd = open(BAT_CAPACITY_PATH, O_RDONLY);
    if (bat_capacity_fd < 0) {
        LOG_ERROR("Failed to open %s\n", BAT_CAPACITY_PATH);
        goto error;
    }
    usb_current_max_fd = open(USB_CURRENT_MAX_PATH, O_RDONLY);
    if (usb_current_max_fd < 0) {
        LOG_ERROR("Failed to open %s\n", USB_CURRENT_MAX_PATH);
        goto error_close_bat;
    }
#ifndef __ANDROID_RECOVERY__
    usb_online_fd = open(USB_ONLINE_PATH, O_RDONLY);
    if (usb_online_fd < 0) {
        LOG_ERROR("Failed to open %s\n", USB_ONLINE_PATH);
        goto error_close_usb_max;
    }
#endif

    while (true) {
#ifndef __ANDROID_RECOVERY__
        if (read_fd_to_int(usb_online_fd, &usb_online_new)) {
            if (usb_online != usb_online_new) {
                usb_online = usb_online_new;
                if (usb_online) {
                    force_update = true;
                } else {
                    stop_active_led();
                    sleep(UPDATE_INTERVAL_SEC);
                    continue;
                }
            } else if (!usb_online) {
                sleep(UPDATE_INTERVAL_SEC);
                continue;
            }
        }
#endif

        if (read_fd_to_int(usb_current_max_fd, &usb_current_max_new)) {
            if (usb_current_max != usb_current_max_new) {
                usb_current_max = usb_current_max_new;
                handle_usb_current_max_update();
            }
        }

        if (read_fd_to_int(bat_capacity_fd, &bat_capacity_new)) {
            if (force_update || bat_capacity != bat_capacity_new) {
                force_update = false;
                bat_capacity = bat_capacity_new;
                (*handle_battery_capacity_update_callback)();
            }
        }

        sleep_with_sw_blink(UPDATE_INTERVAL_SEC);
    }

#ifndef __ANDROID_RECOVERY__
    close(usb_online_fd);
error_close_usb_max:
#endif
    close(usb_current_max_fd);
error_close_bat:
    close(bat_capacity_fd);
error:
    if (kmsg_fd >= 0) close(kmsg_fd);
    return 1;
}
