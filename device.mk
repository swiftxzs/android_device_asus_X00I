TARGET_KERNEL_VERSION := 4.19
TARGET_HAS_NO_CONSUMERIR := true

# Copyright (C) 2021-2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0

# Shipping API level
PRODUCT_SHIPPING_API_LEVEL := 25

# AAPT & Boot animation
PRODUCT_AAPT_CONFIG := normal
PRODUCT_AAPT_PREF_CONFIG := xhdpi
TARGET_SCREEN_HEIGHT := 1280
TARGET_SCREEN_WIDTH := 720

# Pre-optimize core UI apps for faster launch on Cortex-A53
PRODUCT_DEXPREOPT_SPEED_APPS += \
    SystemUI \
    TrebuchetQuickStep \
    Settings \
    Dialer

# System-level memory, ZRAM, TCP and tracing tuning
PRODUCT_PROPERTY_OVERRIDES += \
    ro.config.zram=true \
    persist.sys.zram_enabled=1 \
    dalvik.vm.heapstartsize=8m \
    dalvik.vm.heapgrowthlimit=192m \
    dalvik.vm.heapsize=384m \
    dalvik.vm.heaptargetutilization=0.75 \
    dalvik.vm.heapminfree=2m \
    dalvik.vm.heapmaxfree=8m \
    net.tcp.default_init_rwnd=60 \
    persist.traced.enable=0

# X00I-specific overrides (placed BEFORE mithorium-common so first-match wins)
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/audio/audio_platform_info.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_platform_info.xml \
    $(LOCAL_PATH)/audio/mixer_paths_mtp.xml:$(TARGET_COPY_OUT_VENDOR)/etc/mixer_paths_mtp.xml \
    $(LOCAL_PATH)/audio/sound_trigger_mixer_paths.xml:$(TARGET_COPY_OUT_VENDOR)/etc/sound_trigger_mixer_paths.xml \
    $(LOCAL_PATH)/audio/sound_trigger_platform_info.xml:$(TARGET_COPY_OUT_VENDOR)/etc/sound_trigger_platform_info.xml \
    $(LOCAL_PATH)/configs/thermal-engine.conf:$(TARGET_COPY_OUT_VENDOR)/etc/thermal-engine.conf \
    $(LOCAL_PATH)/permissions/android.hardware.fingerprint.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.fingerprint.xml \
    $(LOCAL_PATH)/keylayout/gf5216.kl:$(TARGET_COPY_OUT_VENDOR)/usr/keylayout/gf5216.kl \
    $(LOCAL_PATH)/keylayout/qcom-tpd.kl:$(TARGET_COPY_OUT_VENDOR)/usr/keylayout/qcom-tpd.kl \
    $(LOCAL_PATH)/keylayout/msm8952-snd-card-mtp_Button_Jack.kl:$(TARGET_COPY_OUT_VENDOR)/usr/keylayout/msm8952-snd-card-mtp_Button_Jack.kl \
    $(LOCAL_PATH)/keylayout/qwerty.kl:$(TARGET_COPY_OUT_VENDOR)/usr/keylayout/qwerty.kl

# Inherit proprietary X00I vendor BEFORE mithorium-common so ASUS Pie blobs (librpmb, sensors, gatekeeper, adreno fw) win
$(call inherit-product, vendor/asus/X00I/X00I-vendor.mk)

# Inherit from mithorium-common
$(call inherit-product, device/xiaomi/mithorium-common/mithorium.mk)

# Runtime Vendor RRO Overlay (5000 mAh power_profile)
PRODUCT_PACKAGES += \
    X00IFrameworksResOverlay

# Overlays
DEVICE_PACKAGE_OVERLAYS += \
    device/asus/X00I/overlay \
    device/asus/X00I/overlay-lineage

# Fingerprint shim, Offline Charger LED & Rootdir
PRODUCT_PACKAGES += \
    gxfp_shim \
    vendor.gx_fpd.rc \
    charger_led_x00i \
    charger_led_recovery_x00i \
    init.x00i.rc \
    init.x00i.sh \
    fstab.qcom

# Soong namespace
PRODUCT_SOONG_NAMESPACES += \
    device/asus/X00I

# Compile lineage-sdk overlay statically so Battery/Notification light capabilities load reliably
PRODUCT_ENFORCE_RRO_EXCLUDED_OVERLAYS += \
    device/asus/X00I/overlay-lineage
