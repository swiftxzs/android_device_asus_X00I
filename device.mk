TARGET_KERNEL_VERSION := 4.19

#
# Copyright (C) 2021 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

# Inherit from msm8937-common
$(call inherit-product, device/xiaomi/mithorium-common/mithorium.mk)

# Shipping API level
PRODUCT_SHIPPING_API_LEVEL := 25

# AAPT
PRODUCT_AAPT_CONFIG := normal
PRODUCT_AAPT_PREF_CONFIG := xhdpi

# Boot animation
TARGET_SCREEN_HEIGHT := 1280
TARGET_SCREEN_WIDTH := 720

# Runtime Vendor RRO Overlay (applies on GSIs)
PRODUCT_PACKAGES += \
    X00IFrameworksResOverlay

# Overlay
DEVICE_PACKAGE_OVERLAYS += \
    $(LOCAL_PATH)/overlay \
    $(LOCAL_PATH)/overlay-lineage

# Audio configs
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/audio/audio_platform_info.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_platform_info.xml \
    $(LOCAL_PATH)/audio/mixer_paths_mtp.xml:$(TARGET_COPY_OUT_VENDOR)/etc/mixer_paths_mtp.xml \
    $(LOCAL_PATH)/audio/sound_trigger_mixer_paths.xml:$(TARGET_COPY_OUT_VENDOR)/etc/sound_trigger_mixer_paths.xml \
    $(LOCAL_PATH)/audio/sound_trigger_platform_info.xml:$(TARGET_COPY_OUT_VENDOR)/etc/sound_trigger_platform_info.xml

# Fingerprint
PRODUCT_PACKAGES += \
    gxfp_shim

# Input
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/keylayout/gf5216.kl:$(TARGET_COPY_OUT_VENDOR)/usr/keylayout/gf5216.kl \
    $(LOCAL_PATH)/keylayout/qwerty.kl:$(TARGET_COPY_OUT_VENDOR)/usr/keylayout/qwerty.kl

# Rootdir
PRODUCT_PACKAGES += \
    vendor.gx_fpd.rc \
    init.x00i.rc \
    fstab.qcom

# Soong
# Use the explicit path instead of $(LOCAL_PATH): product makefiles are not
# guaranteed to have LOCAL_PATH pointing at this directory.
PRODUCT_SOONG_NAMESPACES += \
    device/asus/X00I

# Vendor properties (X00I PSI LMK & ZRAM tuning)

# Inherit vendor
$(call inherit-product, vendor/asus/X00I/X00I-vendor.mk)
