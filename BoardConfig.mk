# Board configuration for ASUS ZenFone 4 Max / 4 Max Pro (X00I / X00ID / ZC554KL)
# Mi-Thorium (mithorium-common) + Linux 4.19.325-cip138-st22 Clang ThinLTO + PSI + FBE v2 + SELinux Enforcing

DEVICE_PATH := device/asus/X00I

# Kernel
TARGET_KERNEL_VERSION := 4.19
TARGET_USES_MITHORIUM_KERNEL := false
TARGET_PREBUILT_KERNEL := $(DEVICE_PATH)/prebuilt/Image.gz-dtb
TARGET_FORCE_PREBUILT_KERNEL := true
TARGET_KERNEL_CONFIG := vendor/x00i_defconfig

# Use ASUS Pie Keymaster/GateKeeper HALs (extracted in vendor/asus/X00I)
TARGET_USES_DEVICE_SPECIFIC_KEYMASTER := false
TARGET_USES_DEVICE_SPECIFIC_GATEKEEPER := false

# Declare vendor fs type BEFORE including mithorium-common so sepolicy.mk builds vendor sepolicy cleanly
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := squashfs
BOARD_VENDORIMAGE_SQUASHFS_COMPRESSOR := lz4
TARGET_USES_PREBUILT_VENDOR_SEPOLICY := false

# Inherit from Mi-Thorium common
TARGET_HAS_NO_CONSUMERIR := true
-include device/xiaomi/mithorium-common/BoardConfigCommon.mk

# Kernel cmdline (SELinux Enforcing, no earlycon hang, PSI enabled)
BOARD_KERNEL_CMDLINE := androidboot.hardware=qcom msm_rtb.filter=0x237 ehci-hcd.park=3 lpm_levels.sleep_disabled=1 androidboot.bootdevice=7824900.sdhci loop.max_part=7 androidboot.usbconfigfs=true androidboot.init_fatal_reboot_target=recovery
BOARD_MKBOOTIMG_ARGS := --ramdisk_offset 0x02800000 --tags_offset 0x00000100

# Assert & Display
TARGET_BOARD_INFO_FILE := $(DEVICE_PATH)/board-info.txt
TARGET_OTA_ASSERT_DEVICE := X00I,X00ID,ASUS_X00ID
TARGET_SCREEN_DENSITY := 320

# System-as-Root & Partitions (verified from /proc/partitions on ASUS_X00ID)
BOARD_BUILD_SYSTEM_ROOT_IMAGE := true
TARGET_USES_CACHE_AS_VENDOR := true
BOARD_BOOTIMAGE_PARTITION_SIZE := 67108864
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 67108864
BOARD_SYSTEMIMAGE_PARTITION_SIZE := 4026531840
BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_VENDORIMAGE_PARTITION_SIZE := 367001600
BOARD_CACHEIMAGE_PARTITION_SIZE := 67108864
BOARD_CACHEIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_PERSISTIMAGE_PARTITION_SIZE := 33554432
BOARD_USERDATAIMAGE_PARTITION_SIZE := 25564265472
TARGET_USERIMAGES_USE_F2FS := true
BOARD_USERDATAIMAGE_FILE_SYSTEM_TYPE := f2fs
TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/rootdir/etc/recovery.fstab

# Properties, Security Patch, VINTF & SEPolicy
TARGET_VENDOR_PROP += $(DEVICE_PATH)/vendor.prop
VENDOR_SECURITY_PATCH := 2020-03-05
DEVICE_MANIFEST_FILE += $(DEVICE_PATH)/manifest_x00i.xml
DEVICE_FRAMEWORK_COMPATIBILITY_MATRIX_FILE += $(DEVICE_PATH)/framework_compatibility_matrix_x00i.xml
BOARD_VENDOR_SEPOLICY_DIRS += $(DEVICE_PATH)/sepolicy/vendor

# Build
BUILD_BROKEN_DUP_RULES := true

# Inherit proprietary X00I board vendor makefile
-include vendor/asus/X00I/BoardConfigVendor.mk
