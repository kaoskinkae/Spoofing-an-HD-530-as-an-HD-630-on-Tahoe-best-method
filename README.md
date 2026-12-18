# Presenting Intel HD 530 as HD 630 on macOS Tahoe

> **Original work and credits**
>
> **Acidanthera and the WhateverGreen contributors** document the [Intel graphics patching methods](https://github.com/acidanthera/WhateverGreen/blob/master/Manual/FAQ.IntelHD.en.md). The connector values here come from a specific Skylake setup.

[![guide · Tahoe](https://img.shields.io/badge/guide-Tahoe-166b72?style=flat)](https://github.com/kaoskinkae/Spoofing-an-HD-530-as-an-HD-630-on-Tahoe-best-method/releases) [![GitHub release downloads](https://img.shields.io/github/downloads/kaoskinkae/Spoofing-an-HD-530-as-an-HD-630-on-Tahoe-best-method/total?label=downloads&color=385878)](https://github.com/kaoskinkae/Spoofing-an-HD-530-as-an-HD-630-on-Tahoe-best-method/releases)

This Skylake example separates the reported device ID, memory settings and HDMI connector data. Treat the values as a record of one board. A changed model name alone cannot confirm acceleration.

<img width="1465" height="272" alt="Screenshot" src="https://github.com/user-attachments/assets/c8c13296-ddf6-4dbd-93b9-375c612e42e2" />

## Open research · HD 530 without device-ID spoofing

> **First attempt ended in a kernel panic.** The working example below uses `device-id = 12590000` and does not inject `AAPL,ig-platform-id`. The experimental SKLinKBL injector has not demonstrated acceleration with the original ID.

[Study in English](SKLinKBL/README.md) · [Estudio en castellano](SKLinKBL/README.es.md) · [Claude’s original PDF](SKLinKBL/SKLinKBL-guia-completa.pdf) · [Share evidence in issue #2](https://github.com/kaoskinkae/Spoofing-an-HD-530-as-an-HD-630-on-Tahoe-best-method/issues/2)

## Upstream releases · 2026-12-13

Review [acidanthera/WhateverGreen 1.7.1](https://github.com/acidanthera/WhateverGreen/releases/tag/1.7.1) and its dependency [acidanthera/Lilu 1.7.2](https://github.com/acidanthera/Lilu/releases/tag/1.7.2) together before comparing framebuffer patches.

[Verified package names, authors and checksums](https://github.com/kaoskinkae/kaoskinkae/blob/main/KEXTS.md)

## Reference configuration

[config.plist.zip (V1.0.0)](https://github.com/kaoskinkae/Spoofing-an-HD-530-as-an-HD-630-on-Tahoe-best-method/releases/tag/V1.0.0) records the example at `PciRoot(0x0)/Pci(0x2,0x0)`. Compare its graphics properties with your own configuration. Keep your existing EFI and machine identifiers.

## Device identity and memory

| Property | Example value | Purpose |
| --- | --- | --- |
| `device-id` | `12590000` | Reports ID `0x5912` in little-endian form |
| `AAPL,slot-name` | `Internal@0,2,0` | Slot label |
| `device_type` | `VGA compatible controller` | Device description |
| `model` | `Intel HD Graphics 530` | Keeps the physical GPU name visible |
| `hda-gfx` | `onboard-1` | Associates graphics and display audio |
| `framebuffer-patch-enable` | `01000000` | Enables framebuffer patching |
| `framebuffer-fbmem` | `00009000` | 9 MiB in this configuration |
| `framebuffer-stolenmem` | `00003001` | 19 MiB in this configuration |

Check firmware memory settings and the selected framebuffer before applying memory overrides. See the [WhateverGreen Intel graphics manual](https://github.com/acidanthera/WhateverGreen/blob/master/Manual/FAQ.IntelHD.en.md) for platform-specific requirements.

## HDMI connector data

The original example uses `framebuffer-con1-enable = 01000000`. If only the connector type needs changing, compare `framebuffer-con1-type = 00080000` with the current value. A full `alldata` record also changes routing and flags. Confirm the connector index and BusID first.

```plist
<key>framebuffer-con1-alldata</key>
<data>AQUKAAAIAACHAQAA</data> <!-- Hex: 01050A00 00080000 87010000 -->
<key>framebuffer-con2-alldata</key>
<data>AgQKAAAIAACHAQAA</data> <!-- Hex: 02040A00 00080000 87010000 -->
```

These two XML entries are fragments of a DeviceProperties dictionary. Each Base64 value decodes to 12 bytes.

| Field | Connector 1 | Connector 2 |
| --- | --- | --- |
| Index, BusID, pipe and padding | `01050A00` | `02040A00` |
| HDMI type | `00080000` | `00080000` |
| Flags | `87010000` | `87010000` |

## Test one output at a time

Keep a bootable EFI backup. Record the original connector map, then test one change per boot. Check acceleration, HDMI audio, cable reconnection and wake separately. If an output goes dark, restore the previous EFI before testing a different route.

[Verify the ZIP checksum](https://github.com/kaoskinkae/kaoskinkae/blob/main/CHECKSUMS.md#spoofing-an-hd-530-as-an-hd-630-on-tahoe-best-method) · [Creator directory](https://github.com/kaoskinkae/kaoskinkae/blob/main/CREDITS.md)

[![GitHub · kaoskinkae | YouTube · Hackintosh España — More than a club...](https://raw.githubusercontent.com/kaoskinkae/kaoskinkae/main/assets/signature.svg)](https://www.youtube.com/channel/UC9ZWGmlQehkUruNIhNRYwBw)
