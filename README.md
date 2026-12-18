# Device Tree for Asus Zenfone 4 Max / 4 Max Pro (ZC554KL)

Codename: **X00I** — stock model **ASUS_X00ID**.

This tree targets the Snapdragon 430 (MSM8937) variants with 3 GB RAM / 32 GB
storage. The 16 GB / 2 GB RAM Snapdragon 425 (MSM8917) variant is **not**
supported — it does not boot this ROM.

## Spec Sheet

| Feature                 | Specification                               |
| :---------------------- | :------------------------------------------ |
| CPU                     | Octa-core 1.4 GHz Cortex-A53                |
| Chipset                 | Qualcomm MSM8937 Snapdragon 430             |
| GPU                     | Adreno 505                                  |
| Memory                  | 2/3 GB                                      |
| Shipped Android Version | 7.1.1 (Pie firmware required to boot)       |
| Storage                 | 16/32 GB                                    |
| MicroSD                 | Up to 256 GB                                |
| Battery                 | 5000 mAh (non-removable)                    |
| Dimensions              | 154 x 76.9 x 8.9 mm                         |
| Display                 | 1280x720 pixels, 5.5"                       |
| Rear Camera             | 16 MP + 5 MP, LED flash (Pro) / 13 MP       |
| Front Camera            | 16 MP (Pro) / 8 MP                          |
| Release Date            | September 2017                              |

## Building

LineageOS 18.1 (Android 11) is the last branch this device was built for.
18.1 is end-of-life upstream; the branches are frozen, so "latest" means the
final state of `lineage-18.1`.

Requirements: Linux (Ubuntu 20.04+), ~300 GB disk, 32 GB RAM recommended,
OpenJDK 11.

```bash
repo init -u https://github.com/LineageOS/android.git -b lineage-18.1 --git-lfs
# add the local manifest from local_manifests/X00I.xml to .repo/local_manifests/
repo sync -c -j8 --force-sync --no-clone-bundle --no-tags

source build/envsetup.sh
lunch lineage_X00I-userdebug
mka bacon
```

The device **must** be on stock Pie firmware (`16.0200.1907.28` or newer).
Oreo and Nougat firmware will not boot this ROM.

Vendor blobs live on the `wip/lineage-18.1` branch of
`asus-msm8937-devs/android_vendor_asus` — they are *not* on `lineage-18.1`
(that branch only carries X00P/X00TD/X01AD/X01BD/Z01R/flox). To regenerate
them from a device or a firmware dump, run `./extract-files.sh` from this
directory (it calls the common tree's extractor, which needs
`tools/extract-utils` from the LineageOS manifest).

## Porting notes (vs. the 2021 tree)

- Line endings normalized to LF (BoardConfig.mk, device.mk and README.md were
  committed with CRLF, which breaks make on Linux), plus `.gitattributes` to
  keep it that way.
- Added `lineage.dependencies` so `repo`/`roomservice` pulls the common tree.
- `PRODUCT_SOONG_NAMESPACES` uses `device/asus/X00I` instead of
  `$(LOCAL_PATH)`, which is not guaranteed to be set in product makefiles.
- Added `TARGET_OTA_ASSERT_DEVICE := X00I,X00ID,ASUS_X00ID` so OTA packages
  accept the stock model name.
- `BOARD_VNDK_RUNTIME_DISABLE := true` is intentional: the common tree sets
  `BOARD_VNDK_VERSION := current`, but the prebuilt QTI blobs are not VNDK
  compliant.

## Credits

- Sebastiano Barezzi (SebaUbuntu) and the asus-msm8937-devs team for the
  original device, common, kernel and vendor trees.
- The LineageOS project.
