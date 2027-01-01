#!/vendor/bin/sh
# ASUS ZenFone 4 Max (X00I) early ZRAM + daily-driver post-boot tuning

if [ "$1" = "zram" ]; then
    # Early-boot 2 GB ZSTD ZRAM setup (runs on post-fs-data before swap is active)
    zram_sz=$(cat /sys/block/zram0/disksize 2>/dev/null || echo 0)
    if [ "$zram_sz" -eq 0 ]; then
        echo zstd > /sys/block/zram0/comp_algorithm
        echo 2147483648 > /sys/block/zram0/disksize
        /vendor/bin/toybox_vendor mkswap /dev/block/zram0
        /vendor/bin/toybox_vendor swapon /dev/block/zram0 -p 32758
    fi
    exit 0
fi

# VM tuning for 3/4 GB RAM + ZSTD ZRAM
echo 0 > /proc/sys/vm/page-cluster
echo 100 > /proc/sys/vm/swappiness
echo 60 > /proc/sys/vm/vfs_cache_pressure
echo 5 > /proc/sys/vm/dirty_background_ratio
echo 15 > /proc/sys/vm/dirty_ratio
echo 15 > /proc/sys/vm/stat_interval

# Fallback: if early zram didn't run or is smaller/not zstd, configure safely
zram_sz=$(cat /sys/block/zram0/disksize 2>/dev/null || echo 0)
if [ "$zram_sz" -lt 2147483648 ]; then
    /vendor/bin/toybox_vendor swapoff /dev/block/zram0 2>/dev/null
    echo 1 > /sys/block/zram0/reset
    echo zstd > /sys/block/zram0/comp_algorithm
    echo 2147483648 > /sys/block/zram0/disksize
    /vendor/bin/toybox_vendor mkswap /dev/block/zram0
    /vendor/bin/toybox_vendor swapon /dev/block/zram0 -p 32758
fi

# eMMC HS400 I/O tuning (128 KB readahead, zero iostats/entropy lock overhead)
echo 0 > /sys/block/mmcblk0/queue/iostats
echo 0 > /sys/block/mmcblk0/queue/add_random
echo 128 > /sys/block/mmcblk0/queue/read_ahead_kb
echo 64 > /sys/block/mmcblk0/queue/nr_requests

# CPU schedutil daily-driver tuning (fast ramp-up, smooth step-down)
for c in cpu0 cpu4; do
    gov="/sys/devices/system/cpu/$c/cpufreq/schedutil"
    if [ -d "$gov" ]; then
        echo 500 > "$gov/up_rate_limit_us"
        echo 20000 > "$gov/down_rate_limit_us"
        echo 85 > "$gov/hispeed_load"
    fi
done
[ -f /sys/devices/system/cpu/cpu0/cpufreq/schedutil/hispeed_freq ] && echo 1094400 > /sys/devices/system/cpu/cpu0/cpufreq/schedutil/hispeed_freq
[ -f /sys/devices/system/cpu/cpu4/cpufreq/schedutil/hispeed_freq ] && echo 902400 > /sys/devices/system/cpu/cpu4/cpufreq/schedutil/hispeed_freq
