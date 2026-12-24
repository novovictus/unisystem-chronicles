# VS. Super Mario Bros. ROM Preservation

This document records the installed VS. Super Mario Bros. ROM kit, its observed physical EPROM population, and the procedure for dumping and verifying the original chips with a GQ-4X programmer.

## Installed kit

```text
Game:        VS. Super Mario Bros.
Kit family:  MDS-SM4
Board:       Nintendo MDS-01-CPU
PPU:         RP2C04-0004
PPU marks:   4L3 21
Provenance:  Nintendo of America envelope, shipped January 2000
```

The January 2000 date is from the Nintendo of America shipping envelope. Treat it as service-stock or replacement-kit provenance, not as the original game release date.

## ROM labels and filenames

The six UV EPROMs are labeled with operator-facing dual socket locations. Preserve the printed capitalization and spacing when recording physical labels.

```text
MDS-SM4 1Aor6A
MDS-SM4 1Bor6B
MDS-SM4 1Cor6C
MDS-SM4 1Dor6D
MDS-SM4 2Aor8A
MDS-SM4 2Bor8B
```

Suggested dump filenames preserve label capitalization while replacing spaces with underscores:

```text
MDS-SM4_1Aor6A.bin
MDS-SM4_1Bor6B.bin
MDS-SM4_1Cor6C.bin
MDS-SM4_1Dor6D.bin
MDS-SM4_2Aor8A.bin
MDS-SM4_2Bor8B.bin
```

Expected size for each dump:

```text
8192 bytes / 0x2000
```

## Observed EPROM population

The Nintendo sticker family is consistent, but the six sockets contain mixed manufacturers and part markings. Preserve that mixed population as physical kit provenance.

```text
MDS-SM4 1Aor6A
Manufacturer: Intel
Part:         D2764A
Body marks:   U4120008S; PGM@12.5V; (c)INTEL '83

MDS-SM4 1Bor6B
Manufacturer: Intel
Part:         D2764A-3
Body marks:   U40522725; PGM@12.5V; (c)INTEL '83

MDS-SM4 1Cor6C
Manufacturer: Intel
Part:         D2764A-3
Body marks:   U4052269S; PGM@12.5V; (c)INTEL '83

MDS-SM4 1Dor6D
Manufacturer: Intel
Part:         D2764A-3
Body marks:   U3491199S; PGM@12.5V; (c)INTEL '83

MDS-SM4 2Aor8A
Manufacturer: Mitsubishi
Part:         M5L2764K
Body marks:   8413AM; JAPAN

MDS-SM4 2Bor8B
Manufacturer: Mitsubishi
Part:         M5L2764K
Body marks:   8414A1; JAPAN
```

The first four ROMs are Intel `D2764A` / `D2764A-3` devices. The two `2Aor8A` and `2Bor8B` ROMs are Mitsubishi `M5L2764K` devices. All observed parts are 2764-class 8 KiB UV EPROMs.

## 2026-12-24 - Original EPROM dump and verification

All six original EPROMs were read on the Windows 7 bench laptop using the GQ-4X and GQUSBprg. The relevant device profiles are `D2764A` for the four Intel devices and `M5L2764` for the two Mitsubishi devices. The originals were handled one at a time using read-only operations. Each accepted image is 8192 bytes, with at least two matching reads; the six accepted images total 49152 bytes (48 KiB).

### Programmer contact and read-path troubleshooting

The diagnostic history was retained because a repeated, byte-identical read was not sufficient to establish accuracy.

| Device / test | Observation | CRC32 |
| --- | --- | --- |
| 1A initial read and verification | Both reads matched, but D5 (pin 17) was high at every address. | `3ce8fbfc` |
| 1A after programmer cleaning | Both subsequent reads matched the reference; 4656 byte positions differed from the original failed read only in D5. | `1abf053c` |
| 1B initial read and verification | Both reads matched, but D1 (pin 12) was high at every address. | `ea0ce75a` |
| 1B successful retest and verification | Both reads matched the reference. | `b1b87893` |
| 1C first read and verification | Both reads matched the reference. | `5e3fb550` |
| 1D initial attempts | Each returned all `FF`, despite cleaning the EPROM pins twice and using speed `-2` on the fourth attempt. | `b4293435` |
| 1C diagnostic control | A previously validated EPROM now produced 6808 changed bytes, attributable exclusively to D2 (pin 13) and D5 (pin 17) being forced high. | `a37a093a` |
| 1C after bench troubleshooting | The correct contents were recovered again. | `5e3fb550` |
| 1D after bench troubleshooting | Two reads matched each other and the reference. | `be4d5436` |
| 2A and 2B | The Mitsubishi pair passed their initial reads and verification reads. | `15506b86`, `42418d40` |

During initial troubleshooting of 1A, the programmer socket was visibly dirty; an isopropyl-alcohol cleaning produced a dark cotton swab. The socket was also brushed with brass and treated with DeoxIT. Later, after the 1C control failed, the USB cable was disconnected, both ends of the cable and the programmer socket were cleaned again, and the laptop was rebooted. The subsequent 1C and 1D results were correct.

The changing stuck-high bit patterns, including D5 appearing on two different EPROMs and the failed reread of a previously validated device, implicated an intermittent programmer/read-path problem rather than establishing a defective original EPROM. The combined cleaning, reconnection and reboot restored successful reads; the individual root cause was not isolated.

### Verified preservation manifest

The accepted reads were compared byte-for-byte and independently matched the CRC32 and SHA-1 metadata for the MAME VS. Super Mario Bros. Set E Rev 4 (`suprmrio`), as documented in the [MAME VS. System driver](https://github.com/mamedev/mame/blob/master/src/mame/nintendo/vsnes.cpp). The actual contents of this cabinet's installed ROMs therefore match that documented set. The physical MDS-SM4 labels and mixed-manufacturer inventory above remain the provenance record.

| Final filename | Matching reads | CRC32 | SHA-1 | SHA-256 |
| --- | ---: | --- | --- | --- |
| `MDS-SM4-1Aor6A.bin` | 2 | `1abf053c` | `f17db88ce0c9bf1ed88dc16b9650f11d10835cec` | `ff0e6090ddc0d10bce56a2ce8d6710d03a9015f535a76c9ee5341ede800b062b` |
| `MDS-SM4-1Bor6B.bin` | 2 | `b1b87893` | `8563ceaca664cf4495ef1020c07179ca7e4af9f3` | `e65bab1eb2d0747acbfe1b51be3e27ff5cd2893ad9e6f902fd37aced7ba86894` |
| `MDS-SM4-1Cor6C.bin` | 3 | `5e3fb550` | `de4494e4dd52f7f7b04cf1d9019fd89fb90eaca9` | `615c7b270bce31759b7aeeb966a4f0afccd04f76ba654d6f4f5fa05f92547386` |
| `MDS-SM4-1Dor6D.bin` | 2 | `be4d5436` | `08162a7c987f1939d09bebdb676f596c86abf465` | `dcab9a3c79ff99cd3366c85596a3677d346d65b859c77e89056ef9a62388adbe` |
| `MDS-SM4-2Aor8A.bin` | 2 | `15506b86` | `69ecf7a3cc8bf719c1581ec7c0d68798817d416f` | `b26ea7836d3bb370a9d4551471c096671ac074c7329b29076cec5ab366303cc0` |
| `MDS-SM4-2Bor8B.bin` | 2 | `42418d40` | `22ab61589742cfa4cc6856f7205d7b4b8310bc4d` | `bd5e7f307e1c3c3458b9cdfb3db7deb751f238079ee0db78ed75c20d60ff081d` |

The final preservation filenames use hyphens and the original dual socket designations. The validated files were renamed from the successful working reads as needed, then their SHA-256 hashes were rechecked after renaming.

- `SMB4_BU`: clean preservation backup containing one accepted binary per EPROM, plus `SHA256-manifest.csv`.
- `SMB4diag.zip`: complete bench diagnostic archive, including failed and successful reads, verification duplicates, batch scripts and comparison logs. All 34 extracted diagnostic files were checked against the archive before the redundant working copies were removed.
- The diagnostic archive's SHA-256 is `0b1519b1dad86f3a92e32a206aa2970726f8f79d34010b4879272d8d0921a7dc`; it was verified intact and unchanged during cleanup.

The original ROM contents have been preserved. Programming replacement EPROMs and subsequent cabinet power-up/functional testing are separate future steps.
