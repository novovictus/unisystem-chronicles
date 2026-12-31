# EPROM Programming Notes

This file records cabinet-specific EPROM stock, handling, erasing, programming, and bench-tool notes for the Nintendo VS. UniSystem restoration.

## Current EPROM stock and acquisition, 2026-06-10

A batch of pulled Texas Instruments 27C256-family UV EPROMs and 28-pin machined-pin DIP sockets:

- Device family: `27C256` EPROM.
- Organization: `32K x 8`, equal to 256 Kbit.
- Package: `DIP-28`.
- Quantity: 10 pieces.
- Condition: grab bag from various manufacturers, described as pulls that need cleaning and erasing.

Markings on the EPROMs include variations of:

- `TMS27C256JL`
- `TMS JL 27C256`
- `27C256`
- manufacturing/date/lot codes such as `8745`, `8935`, `9145`, and similar codes
- factory/location markings such as `SINGAPORE`

The parts show visible package, window, and marking differences, but the markings are consistent with TI TMS27C256JL-family UV EPROMs.

## UV eraser setup and mods, 2026-06-25 / 2026-07-03

The current UV eraser is an AY / Patriot-style EPROM eraser. Prior use suggests that a 20-minute cycle may not always fully erase EPROMs.

### Tray and reflector experiment sequence

The lower-tray work is being retained as an experiment sequence.

1. Compact-mirror proof of concept: a small makeup/compact mirror was first used as a removable, non-conductive riser and visible-reflection test surface. This validated the value of raising and cleaning up the chip-contact area without placing EPROM legs directly on conductive foil.
2. Cut lower mirror: a second-hand mirror was then cut into a rectangle matching the drawer footprint and installed as a fitted non-conductive tray insert/riser. This provided a clean, flat drawer surface and preserved electrical isolation at the chip-contact layer. It may contribute some secondary reflection, but household mirror construction is not assumed to be optimized for 254 nm UV-C reflection.
3. Aluminum cavity reflector: 3M 3340 aluminum HVAC foil tape was added to recover more of the tube lamp output that would otherwise be absorbed by the plastic shell. The tape lettering was stripped with automotive parts cleaner before installation. Strips were cut to match the inner drawer side wall and top lid area.
4. Alpha Nanotech fused quartz plates were selected for the lower tray. The order expected two plates but arrived as two four-packs, providing additional sacrificial stock. Rather than cutting one 50 x 50 x 1 mm pane down to fit the remaining tray width, the working approach is to let the panes overlap/step and use approximately 1 mm aluminum spacer rails to level and support the elevated pane.
5. Destructive quartz cutting test: a sacrificial 1 mm fused-quartz pane was tested with a diamond blade on a handheld angle grinder. Attempt 1 used water, sacrificial wood, and clamping; the cut area visibly overheated almost immediately and the pane fractured within seconds. Attempt 2 used shorter cut cycles, repeated water spray, and a sandwich of thin fiberboard with a flexible buffer layer on both sides. This produced a mildly clean cut roughly three quarters through the pane before final fracture. Conclusion: handheld angle-grinder cutting is not viable due to heat, blade speed, vibration, pressure, and end-of-cut fragility, which make destruction likely without precision diamond/lapidary tooling and continuous coolant.
6. Bottom foil liner and spacer-rail salvage: the bottom tray was pre-emptively lined with foil, using the mirror pane as a cutting template. Salvaged aluminum cable strands measuring just over 1 mm thick are used as the spacer/support material. Sn60/Pb40 solder was rejected for this application because ordinary electronics solder does not reliably wet aluminum and results in solder blobs or cooked foil-tape adhesive.
7. Final mechanical support is a loose three-piece raft made from the salvaged aluminum strands. One straight edge locks in the bottom quartz pane. Two W-shaped pieces, each with short end legs, support the raised pane, prevent shifting, and add rigidity without overbuilding the tray. The raft is intended to provide distributed line support and anti-shift geometry.
8. External safety labeling: supplemental UV warning labels were made from stock photo source, printed on inkjet vinyl sticker paper, cut to size, and applied externally to improve bench visibility of the hazard.

Material/spec notes:

- 3M 3340 aluminum foil tape: high-temperature HVAC foil tape intended for ductwork sealing, with listing/spec language indicating UL 181A-P / UL 181B-FX style use and a service temperature range of -40 F to 300 F (-40 C to 149 C).
- Alpha Nanotech fused quartz 50 x 50 x 1 mm double-side-polished fused quartz plates. Listing specifications claim heat resistance up to 1450 C, resistance to acid/base/organic solvents, laboratory UV-Vis grade, claimed optical suitability over 190-2500 nm, and transmission above 83%.
- Fused quartz was selected over ordinary mirror glass because it is expected to transmit more of the approximately 254 nm UV-C used for EPROM erasure while still electrically isolating the EPROM legs from the aluminum reflector.

The quartz/aluminum lower tray replaces the cut household mirror as the active chip-contact surface. The compact mirror and cut mirror established the mechanical requirements: fitted tray support, EPROM-leg isolation, cleanable surface, and repeatable placement. The quartz iteration attempts to preserve mechanical benefits while reducing UV-C absorption from ordinary mirror glass.

The reflector work is to improve the UV-C cavity geometry, as a tube lamp emits in multiple directions, while the stock housing wastes much of the upward and sideward output into the shell. Side-wall foil, top-lid foil, and a lower aluminum reflector under fused quartz should redirect some of the otherwise wasted light toward the EPROM tray.

### UV-C card positive-control test, 2026-07-03

A QuantaDose / Quanta X Technology reusable UV-C test card stated germicidal UV-C response ranges, roughly 222-280 nm. The specific card contains fine text stating: `When green UV-C is shown 250-270 nm light is present.`

A positive-control video confirmed the card response with the eraser lamp. The lamp was powered for two seconds and the card showed immediate green fluorescence while on.

Video reference:
- https://youtube.com/shorts/X01eHRtFL3A

### Visible-spectrum and shutter tests, 2026-07-26

A small visible-light spectrometer was used to compare an ordinary LED flashlight, the operating eraser lamp, the peephole with its shutter open and closed, and the same flashlight viewed through the installed Kapton layer. The test was intended to document relative visible-light behavior, not to measure the approximately 254 nm UV-C erasure line.

The timestamped captures in the external photo album record the test sequence:

| Capture | Test | Result |
| --- | --- | --- |
| `20260726_152921.jpg` | LED flashlight control | Broad continuous visible-light response used as the baseline. |
| `20260726_153629.mp4` | Spectrometer pointed inside the operating eraser | Narrow mercury-discharge emission features were visible, distinct from the flashlight control. |
| `20260726_153951.jpg` | Peephole open | Detectable visible lamp output and narrow emission features reached the spectrometer through the open peephole. |
| `20260726_154316.jpg` | Peephole closed | The trace dropped to the baseline/no-detectable-output condition, confirming that the external metal shutter blocks the visible path. |
| `20260726_155028.jpg` | Same flashlight covered by Kapton | The response remained visible but was noticeably reduced and altered relative to the uncovered flashlight control. This provides a repeatable, instrument-visible demonstration that the Kapton layer filters some visible light. |

The eraser-lamp spectrum is consistent with a mercury-discharge source because it presents narrow visible emission features rather than the broad continuous response of the white LED flashlight. Exact wavelength labels from the inexpensive spectrometer are treated as approximate and are not used as a lamp calibration.

The flashlight comparison establishes measurable filtering in the visible range: the same source remained detectable through the Kapton, but with a noticeably different and attenuated response. This does not quantify Kapton transmission at 254 nm. UV-C safety evidence remains the separate QuantaDose card result, while the metal slider remains the primary opaque shutter.

### Peephole/shutter safety posture

The stock peephole is treated as a raw UV-C viewing path. The design problem is spectral separation of the hazardous shortwave UV-C, while the operator only needs a visible lamp-on indication.

Kapton tape is installed on the inside of the tray door as a filter containment layer. The metal laptop camera slider on the outside of the tray door is the primary opaque shutter. For a brief status check, the shutter can be opened, allowing a muted visible lamp-on glow without relying on a direct raw UV-C sightline.

The value of the Kapton layer is not simply that it is an electrical insulator. It is used as a thin, thermally tolerant, translucent filter layer that measurably attenuates and alters the visible-light path while still passing enough longer-wavelength glow as a status indicator. Its transmission at the approximately 254 nm erasure wavelength has not been quantitatively measured.

For the peephole test, the shutter window was opened so that only the Kapton layer remained in the sightline. The QuantaDose card was positioned near the peephole and observed by camera. A green ambient glow from the filter was visible, but the card's UV-C indicator did not glow. A baseline photo of the card outside exposure shows its normal appearance and confirms that the positive-control response remained distinguishable from the ambient green glow.

### Cord and strain-relief refurbishment

- The original cheap power cord was desoldered and the original grommet removed.
- The cord entry hole was drilled to fit a new 3/8-inch grommet, a donor cord from the bench stash was soldered in, and wiring was rerouted and secured with Kapton tape.

Photo and video reference:

- External Google Photos album: https://photos.app.goo.gl/2X9sLU1n8wPv37jN6

## 27C256 replacement compatibility research, 2026-12-24

The preservation objective is to retain the original six VS. Super Mario Bros. EPROMs and use the already acquired TI TMS27C256JL-family stock for cabinet operation. The original dump validation, physical chip inventory and preservation hashes are recorded in [VS. Super Mario Bros. ROM Preservation](vs-super-mario-bros-rom-preservation.md).

### Datasheet and motherboard comparison

All original devices (Intel D2764A / D2764A-3 and Mitsubishi M5L2764K) are 28-pin, 5 V read, 8 KiB UV EPROMs. The TMS27C256JL is a 28-pin, 5 V read, 32 KiB CMOS UV EPROM with TTL-compatible I/O. TI's 1988 selection guide explicitly lists the unsuffixed TMS27C256JL as a 250 ns part (5% VCC tolerance), consistent with the original 250 ns-class devices; markings on individual replacement chips should still be checked.

| Pin | Original 2764 family | TMS27C256JL |
| --- | --- | --- |
| 1 | VPP | VPP |
| 14 | GND | GND |
| 20 | /CE | /CE |
| 22 | /OE | /OE |
| 26 | NC | A13 |
| 27 | /PGM | A14 |
| 28 | VCC | VCC |

All other address/data pin assignments match. Pin 26 is the key board-specific difference. The published Nintendo MDS-02-CPU schematic is a useful comparative reference but is not an exact schematic for the installed MDS-01-CPU revision.

Primary references:

- [TI 1988 Semiconductor Products Master Selection Guide, product identification table](https://www.bitsavers.org/components/ti/_dataBooks/1988_SSYC005A_TI_Semiconductor_Products_Circuit_Design_Tools_and_Support_Master_Selection_Guide.pdf#page=129).
- [TI TMS27C256 datasheet, historical 1985 revision](https://deramp.com/downloads/mfe_archive/050-Component%20Specifications/Texas%20Instruments/Memory%20Components/MOSMemory-1986-06-EPROMs%20-%20PROMs.pdf#page=37).
- [Intel 2764A datasheet, pin configuration](https://trackballs.eu/media/Fulcrum/D2764-20.pdf#page=2).
- [Mitsubishi M5L2764K datasheet](https://suzushoweb.com/pdf_file/5704758a278a6.pdf#page=1).
- [Nintendo VS. System schematic, MDS-02-CPU (comparison only)](https://arcarc.xmission.com/PDF_Arcade_Nintendo/VS_Table_Schem.pdf#page=4).

### MDS-01-CPU unpowered socket measurements

Approximately 20 continuity/resistance checks across the empty ROM sockets were consistent. Measurements were made both within individual sockets and between corresponding pins on different sockets.

| Measurement | Observed result |
| --- | --- |
| 27 to 28, within socket | Continuity |
| 26 to 28, within socket | OL / no continuity |
| 26 to 14, within socket | OL / no continuity |
| 14 to 28, within socket | 120 ohms in circuit |
| 14 to 14, across sockets | 0 ohms / continuity |
| 26 to 26, across sockets | OL / no continuity |
| 27 to 27, across sockets | 0 ohms / continuity |
| 28 to 28, across sockets | 0 ohms / continuity |

Pin 27 is common with the +5 V rail, so A14 is held high in the replacement devices. Pin 26 appears individually isolated from both rails and from corresponding pins of other sockets; this strongly supports a floating A13 but does not independently prove the absence of every possible connection. The 120-ohm reading is an unpowered, in-circuit rail resistance, not a live operating-current measurement or PSU validation.

### Programming layout

Each validated 8192-byte original dump is to be repeated four times in a 32768-byte replacement image:

| Replacement address range | Data |
| --- | --- |
| `0x0000-0x1FFF` | Original 8 KiB image |
| `0x2000-0x3FFF` | Identical copy |
| `0x4000-0x5FFF` | Identical copy |
| `0x6000-0x7FFF` | Identical copy |

With A14 high, the upper two banks are selected according to A13; because every bank contains identical data, either selection returns the intended bytes under stable read conditions. This does not guarantee electrically stable behavior of a floating CMOS input. The original 8 KiB artifacts and their hashes remain unchanged; the 32 KiB images are derivative programming files, not replacement archival dumps.

### External field reports and practical precedent

- [KLOV: 27C256 suitable replacement for D2764 EPROM? Tron freeplay](https://forums.arcade-museum.com/threads/27c256-suitable-replacement-for-d2764-eprom-tron-freeplay.376218/) (May 2016). This is the closest documented substitution found. An owner replaced an Intel D2764 with a 27C256 and discussed both floating address inputs and a pull-up resistor. The initial mirrored-image attempt failed because an extra zero byte had been accidentally inserted before one of the 8 KiB blocks, shifting subsequent data. After comparing with an automatically generated image and correcting the error, the original game code operated on the 27C256. No resistor installation was reported; the actual state of the extra address input was not established. A separate issue with modified game code did not invalidate the successful stock-code substitution.
- [KLOV: Which EPROMs to buy?](https://forums.arcade-museum.com/threads/which-eproms-to-buy.397734/) (February 2017). An experienced repairer reports using 27512-family replacements for smaller 28-pin EPROMs including 2764, 27128 and 27256, reducing the number of devices that must be stocked. No pull-up requirement is specified for those native-size substitutions.
- [UKVAC: Advice on replacing 4x2764 with 1x27256](https://www.ukvac.com/forum/threads/advice-on-replacing-4x2764-with-1x27256.24951/) (2014 thread; September 2017 update). A Space Pilot repair/modification used a W27C512 with eight repeated 8 KiB images instead of a 2764. The piggyback implementation used an output-enable connection; no additional address pull-up was reported. This is corroborating evidence for mirroring, not an identical motherboard or chip configuration.
- [Arcade-Cabinets.com resources](https://www.arcade-cabinets.com/resources.shtml) provides dedicated conversion utilities for 2764 images to 27256 and 27512, illustrating that mirroring into larger EPROMs is established arcade repair practice.
- [Making Commodore 64 ROM Socket Adapters](https://weaselsworld.com/library/commodore/archives/peter-schepers-archive/making-commodore-64-rom-socket-adapters/) describes the use of a 4.7 kΩ pull-up or direct logic-level connections for otherwise unused higher address inputs. This supports the engineering practice of defining those inputs, not a finding that pull-ups were required on the Nintendo board.
- [TI: Implications of Slow or Floating CMOS Inputs (SCBA004E)](https://www.ti.com/lit/an/scba004e/scba004e.pdf) explains the general risk of undefined CMOS input levels, including increased supply current and unwanted switching. Mirroring removes the data-selection concern but does not remove these electrical risks.

No independent published case was located establishing either successful operation or a required pull-up for the exact TMS27C256JL substitution on an MDS-01-CPU board. The reports above establish practical precedent for larger EPROM substitutions, but are not a substitute for functional validation on this board.

### Planned functional validation and preservation decision

- Blank-check and program replacement stock with the correct TMS27C256-family programmer profile; validate the complete 32768-byte readback and compare each of the four 8192-byte banks independently against its corresponding original preservation hash.
- After separate PSU and motherboard validation, perform an initial controlled functional test with the mirrored replacements and no added resistors, retaining the originals out of service.
- If instability or abnormal EPROM behavior occurs, test a reversible 10 kΩ pull-up between pins 26 and 28 on a sacrificial 28-pin machined-pin socket. With both A13 and A14 high, only the top 8 KiB bank should be selected. A pull-up is preferable for defined CMOS input levels in long-term operation even if resistor-free testing works.
- Do not modify the original motherboard sockets or original EPROMs. Record any resistor-free and biased test results separately rather than treating a successful programmer readback as proof of cabinet compatibility.

As of 2026-12-24, this is a research and bench-measurement record; the six replacement EPROMs have not yet been programmed or functionally validated in the cabinet.

## Related proposed research, 2026-12-28

The mirrored-image substitution research also motivated a separate proposal to use A13/A14 for selecting four distinct 8 KiB banks per replacement device, coordinated across the original six ROM sockets with removable adapters. See [Reversible VS. UniSystem Modernization](reversible-modernization.md#native-rom-socket-bank-selection). This is an unvalidated extension of the preservation work, not a change to the original dump or clone-validation record.

## 2026-12-31 - P0 replacement EPROM programming and physical readback

All six TI 27C256-family replacement EPROMs for the preferred Tetris Variant A (FF/FF) build were programmed on the Windows 7 GQ-4X bench (hardware revision 2.20, USB software revision 6.39; selected TMS27C256 profile). The first chip's blank check passed. Programming and independent dumping proceeded one device at a time, with each 32768-byte physical readback transferred to a separate BurnTest dump directory. The six uploaded readbacks' SHA-256 checksums were compared against the independently validated programming references.

| Socket | Readback size | Physical SHA-256 | Result |
| --- | ---: | --- | --- |
| 6A | 32768 | `c1cee0307fd70d8334da112f39375c18fc011a10a0b1d8b065d94da3038de9dd` | PASS |
| 6B | 32768 | `47bd803bbcf7f0ca771e9dccd1239396e9a1401267a6c5c73f1c1eda4758c441` | PASS |
| 6C | 32768 | `9cac7921341c7ea776a7bf645ffaf0712d6719d67ca6091024cbe5ea4a7b61a4` | PASS |
| 6D | 32768 | `284a2cbaa7909a724253183df504e37cd2b82fbd0daafa6630483f5247eb9457` | PASS |
| 8A | 32768 | `a6eb2aefc342c5d2bd12eb7ad9346125a1d8a26096e1925c314949a514556912` | PASS |
| 8B | 32768 | `a99d54f4c98e718d31f66ff5950c3fbb1ccc808a371677b0fe3f5edd156e6572` | PASS |

6/6 physical readbacks matched the entire validated image, establishing equality across all 24 bank slices (192 KiB total). The apparent 6A discrepancy was merely Windows 7 CertUtil's space-delimited hex formatting, not changed bytes. Original chip contents, programming references, readbacks and programmer screen captures are retained separately. Physical cabinet operation has not yet been tested.

This supersedes the earlier mirrored-image programming plan: the final four-game candidate is programmed directly, with SMB in bank 0 as the runtime control. The next bench task is the removable P1 power and A/V breakout to bypass the original PSU and CRT, before installing the EPROMs or energizing the motherboard. See [hardware-stage status](reversible-modernization.md#2026-12-31---physical-programming-pass-and-breakout-priority).
