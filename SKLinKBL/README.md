# SKLinKBL · Intel HD 530 on macOS Tahoe

[🇪🇸 Castellano](README.es.md) · [Original Spanish PDF, 6 pages](SKLinKBL-guia-completa.pdf) · [Open discussion #2](https://github.com/kaoskinkae/Spoofing-an-HD-530-as-an-HD-630-on-Tahoe-best-method/issues/2)

> **Experimental · first boot ended in a kernel panic.** No successful accelerated desktop with the original ID has been demonstrated here. Keep the known-working EFI. The PDF records a proposal, including unverified boot changes. Its original script deletes an existing Desktop copy. Use the revised generator only for offline review.

**Question.** Can a desktop Skylake HD 530 keep its real PCI ID `8086:1912` and use the Kaby Lake drivers without presenting itself as an HD 630 (`8086:5912`)? Even a successful result would still use Kaby Lake drivers.

**Test system reported by kaoskinkae** · HP Pavilion 2B47 · Intel Core i5-6400 · HD 530 · iMac17,1 · OpenCore 1.0.8 · Tahoe 26.7 series. The precise build of the failed boot is unknown.

## Pages 1–2 · Driver matching

The PDF reports both KBL drivers at 24.0.5 with the working spoof. The codeless injector adds two IOKit personalities pointing at Apple's drivers. It contains no executable.

| Apple driver | Original personality → added copy | IOClass | IOProbeScore |
| --- | --- | --- | ---: |
| AppleIntelKBLGraphics | Gen7 → Gen7_SKL | IntelAccelerator | 1000 |
| AppleIntelKBLGraphicsFramebuffer | AppleIntelFramebufferController → AppleIntelFramebufferController_SKL | AppleIntelFramebufferController | 80005 |

Both copies use `IOPCIPrimaryMatch = 0x19128086` (device first, vendor second). In a separate static check on Tahoe 26.7.4 (25G429), neither original list contained that ID. The supplied copies differed from their respective local personalities only in this field. Matching alone cannot prove initialization, Metal, hardware video decoding or connector output. GL, MTL, VA and VAME references in the PDF describe companion bundles.

## Pages 2–3 · Actual configuration and proposal

| Item | Working reference supplied | PDF experiment |
| --- | --- | --- |
| IGPU device-id | Data `12 59 00 00` → `0x5912` | Remove the override and verify the effective ID |
| AAPL,ig-platform-id | **Absent** at the IGPU path | Proposed `0x59160000`, a mobile framebuffer |
| Framebuffer | Connector 1 and 2, memory and patch overrides | Several overrides removed together on the failed attempt |
| Kernel → Add | Lilu and WhateverGreen enabled, SKLinKBL absent | Proposed codeless entry after both, empty ExecutablePath and Contents/Info.plist |

[Graphics-only reference](iGPU-reference.plist) · Extracted from `DeviceProperties → Add → PciRoot(0x0)/Pci(0x2,0x0)`. This is a partial dictionary. No complete configuration or personal identifiers are included.

The absence of an explicit property does not identify the runtime framebuffer. The PDF's `AAAWWQ==` decodes to `00 00 16 59`. It is a proposal, not a value to restore. The supplied boot arguments contain neither `igfxframe` nor `-igfxsklaskbl`. WhateverGreen 1.7.1 already selects the Skylake-as-Kaby-Lake code path from Ventura onward. Its documentation describes KBL IDs and labels `igfxframe` for testing. The experiment departs from that documented path.

## Pages 3–4 · What would resolve the question?

The study reports no saved panic backtrace. Removing the spoof and changing framebuffer overrides together prevents isolating the cause. The proposed panic diagnostics are not a record of what ran. The supplied configuration has `PanicNoKextDump` enabled. Sleep and a second HDMI output remain separate questions.

1. Compare existing records against the known-working baseline, tracking one variable at a time. Preserve a separate recovery EFI. No boot test is required to contribute.
2. Report the exact builds, display connector and redacted panic reason and backtrace. A driver name in a trace alone does not establish cause.
3. For any successful boot, show the effective IGPU ID, selected framebuffer, bound accelerator and framebuffer services, Metal support and a working display. A model label or loaded driver alone is insufficient. A codeless injector may be absent from the loaded executable list.

## Pages 5–6 · Review materials

- [Original injector 1.0.0](SKLinKBL.kext/Contents/Info.plist) · [Revised Bash generator](make_SKLinKBL.sh) · [Research ZIP](SKLinKBL-study.zip) · [SHA-256](SHA256SUMS.txt)
- For static inspection only, run `bash make_SKLinKBL.sh 1912` in a writable folder on a Mac with both KBL plists. It creates a new review directory, installs nothing and checks both match strings. The reviewed output matched the submitted plist as parsed data. This does not test booting.

**Credits** · kaoskinkae supplied the hardware case, configuration and first result. Claude prepared the original PDF and generator. Codex reviewed the files, revised the generator and prepared these notes. Apple authored the driver personalities. See Acidanthera and the WhateverGreen contributors’ [1.7.1 options](https://github.com/acidanthera/WhateverGreen/blob/1.7.1/README.md), [graphics code](https://github.com/acidanthera/WhateverGreen/blob/1.7.1/WhateverGreen/kern_igfx.cpp) and [framebuffer tables](https://github.com/acidanthera/WhateverGreen/blob/master/Manual/FAQ.IntelHD.en.md).
