# Board configuration for ASUS ZenFone 4 Max (X00I / X00ID / ZC554KL)
# Mi-Thorium (mithorium-common) + Linux 4.19 ThinLTO

DEVICE_PATH := device/asus/X00I

# Kernel version must be declared BEFORE including mithorium-common
TARGET_KERNEL_VERSION := 4.19
TARGET_USES_MITHORIUM_KERNEL := false
TARGET_PREBUILT_KERNEL := $(DEVICE_PATH)/prebuilt/Image.gz-dtb
TARGET_FORCE_PREBUILT_KERNEL := true
TARGET_KERNEL_CONFIG := vendor/x00i_defconfig

# Use Mi-Thorium LA.UM.9.6.3 Keymaster & Gatekeeper
TARGET_USES_DEVICE_SPECIFIC_KEYMASTER := false
TARGET_USES_DEVICE_SPECIFIC_GATEKEEPER := false

# Declare vendor filesystem type BEFORE including mithorium-common so sepolicy.mk doesn't treat vendor sepolicy as prebuilt
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := squashfs
TARGET_USES_PREBUILT_VENDOR_SEPOLICY := false

# Inherit from Mi-Thorium common
-include device/xiaomi/mithorium-common/BoardConfigCommon.mk

# Override cmdline for X00I (no earlycon hang, permissive during initial bring-up)
BOARD_KERNEL_CMDLINE := androidboot.hardware=qcom msm_rtb.filter=0x237 ehci-hcd.park=3 lpm_levels.sleep_disabled=1 androidboot.bootdevice=7824900.sdhci loop.max_part=7 androidboot.usbconfigfs=true androidboot.init_fatal_reboot_target=recovery androidboot.selinux=permissive

# Assert
TARGET_BOARD_INFO_FILE := $(DEVICE_PATH)/board-info.txt
TARGET_OTA_ASSERT_DEVICE := X00I,X00ID,ASUS_X00ID

# Display
TARGET_SCREEN_DENSITY := 320

# Partitions (verified from /proc/partitions on ASUS_X00ID)
TARGET_USES_CACHE_AS_VENDOR := true
BOARD_BOOTIMAGE_PARTITION_SIZE := 67108864
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 67108864
BOARD_SYSTEMIMAGE_PARTITION_SIZE := 4026531840
BOARD_VENDORIMAGE_PARTITION_SIZE := 367001600
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := squashfs
BOARD_PERSISTIMAGE_PARTITION_SIZE := 33554432
BOARD_USERDATAIMAGE_PARTITION_SIZE := 25564265472

# Build
BUILD_BROKEN_DUP_RULES := true

# Inherit proprietary X00I board vendor makefile
-include vendor/asus/X00I/BoardConfigVendor.mk

# Recovery fstab & filesystem types (required for OTA / bacon zip packaging)
TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/rootdir/etc/fstab.qcom
BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_USERDATAIMAGE_FILE_SYSTEM_TYPE := ext4
TARGET_VENDOR_PROP += $(DEVICE_PATH)/vendor.prop
BOARD_CACHEIMAGE_PARTITION_SIZE := 67108864
BOARD_CACHEIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_MKBOOTIMG_ARGS += --ramdisk_offset 0x02800000 --tags_offset 0x00000100
VENDOR_SECURITY_PATCH := 2020-03-05
