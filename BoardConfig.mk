# Board configuration for ASUS ZenFone 4 Max (X00I / X00ID / ZC554KL)
# Rebased onto Mi-Thorium (mithorium-common) + Linux 4.19

DEVICE_PATH := device/asus/X00I

# Inherit from Mi-Thorium common
-include device/xiaomi/mithorium-common/BoardConfigCommon.mk

# Assert
TARGET_BOARD_INFO_FILE := $(DEVICE_PATH)/board-info.txt
TARGET_OTA_ASSERT_DEVICE := X00I,X00ID,ASUS_X00ID

# Display
TARGET_SCREEN_DENSITY := 320

# Kernel (Linux 4.19, swiftxzs/kernel_msm-4.19)
TARGET_KERNEL_VERSION := 4.19
TARGET_KERNEL_CONFIG := vendor/x00i_defconfig
BOARD_KERNEL_IMAGE_NAME := Image.gz-dtb
BOARD_KERNEL_BASE := 0x80000000
BOARD_KERNEL_PAGESIZE := 2048
BOARD_KERNEL_CMDLINE := androidboot.hardware=qcom msm_rtb.filter=0x237 ehci-hcd.park=3 lpm_levels.sleep_disabled=1 androidboot.bootdevice=7824900.sdhci loop.max_part=7 androidboot.init_fatal_reboot_target=recovery

# Partitions (verified from /proc/partitions on ASUS_X00ID)
# X00I stores /vendor as a squashfs image on the 350 MiB cache partition.
TARGET_USES_CACHE_AS_VENDOR := true
BOARD_BOOTIMAGE_PARTITION_SIZE := 67108864
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 67108864
BOARD_SYSTEMIMAGE_PARTITION_SIZE := 4026531840
BOARD_VENDORIMAGE_PARTITION_SIZE := 367001600
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := squashfs
BOARD_PERSISTIMAGE_PARTITION_SIZE := 33554432
BOARD_USERDATAIMAGE_PARTITION_SIZE := 25564265472

# Use Mi-Thorium LA.UM.9.6.3 Keymaster & Gatekeeper (Android 14/15 keystore2 compat)
TARGET_USES_DEVICE_SPECIFIC_KEYMASTER := false
TARGET_USES_DEVICE_SPECIFIC_GATEKEEPER := false

# Build
BUILD_BROKEN_DUP_RULES := true

# Inherit proprietary X00I board vendor makefile
-include vendor/asus/X00I/BoardConfigVendor.mk
