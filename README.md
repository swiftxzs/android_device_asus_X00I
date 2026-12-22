# Device tree for ASUS ZenFone 4 Max (X00I)

LineageOS 18.1 (Android 11) device tree for the **ASUS ZenFone 4 Max / 4 Max Pro** (ZC554KL, `X00I` / `X00ID`). It builds on Mi-Thorium's `mithorium-common` and uses a Linux 4.19 kernel.

**Just want the ROM?** Get the [releases and flashing guide](https://github.com/swiftxzs/LineageOS_X00I).

> [!IMPORTANT]
> This tree supports the Snapdragon 430 (MSM8937) model. The Snapdragon 425 (MSM8917) model with 2 GB RAM and 16 GB storage does not boot this ROM.

## Device

| Feature | Specification |
| :--- | :--- |
| Chipset | Qualcomm Snapdragon 430 (MSM8937) |
| CPU | Octa-core Cortex-A53, 1.4 GHz |
| GPU | Adreno 505 |
| Memory and storage | 3 GB / 32 GB |
| Display | 5.5", 1280 x 720 |
| Battery | 5000 mAh, non-removable |
| Released | September 2017, with Android 7.1.1 |

## Building

Set up a Linux machine for LineageOS 18.1 builds, then sync with the [X00I manifest](https://github.com/swiftxzs/LineageOS_X00I/blob/main/local_manifests/x00i-18.1.xml). It fetches this tree, the vendor blobs and the Mi-Thorium dependencies.

```bash
mkdir -p ~/lineage-18.1 && cd ~/lineage-18.1
repo init -u https://github.com/LineageOS/android.git -b lineage-18.1 --git-lfs
mkdir -p .repo/local_manifests
curl -fL https://raw.githubusercontent.com/swiftxzs/LineageOS_X00I/main/local_manifests/x00i-18.1.xml \
  -o .repo/local_manifests/x00i-18.1.xml
repo sync -c --force-sync --no-clone-bundle --no-tags -j$(nproc)

source build/envsetup.sh
breakfast X00I
mka bacon -j$(nproc)
```

The phone needs ASUS Android 9 Pie firmware `16.0200.1907.28` before you flash the result.

## How this tree is set up

- **Kernel:** builds use the prebuilt `prebuilt/Image.gz-dtb`. Its source is in [kernel_msm-4.19](https://github.com/swiftxzs/kernel_msm-4.19), and the [porting repo](https://github.com/swiftxzs/zenfone4max-4.19-port) has the kernel manifest.
- **Vendor blobs:** these come from [proprietary_vendor_asus_X00I](https://github.com/swiftxzs/proprietary_vendor_asus_X00I).
- **Partitions:** system-as-root, with the `cache` partition used as `/vendor`.
- **OTA checks:** packages accept `X00I`, `X00ID` and `ASUS_X00ID`.
- **Blob scripts:** `extract-files.sh` and `setup-makefiles.sh` come from the original tree and expect `asus/msm8937-common`. The manifest above does not fetch it.

## License

Source files marked `SPDX-License-Identifier: Apache-2.0` use the Apache License 2.0. The prebuilt kernel is covered by the Linux kernel's GPL-2.0 license.

## Credits

- [SebaUbuntu](https://github.com/SebaUbuntu) and the asus-msm8937-devs team for the original device, common, kernel and vendor trees
- [Mi-Thorium](https://github.com/Mi-Thorium) for `mithorium-common` and the Linux 4.19 platform
- [LineageOS](https://github.com/LineageOS)
