# Reversible VS. UniSystem Modernization

## 2026-12-28 - Initial design intent

This is the initial concept record for a self-funded hobbyist engineering and preservation project. The goal is to make my Nintendo VS. UniSystem usable, maintainable and adaptable without sacrificing its original hardware, wiring or provenance. I intend to document the research openly, invite collaboration and eventually share reproducible designs and bills of materials. Developing a competing commercial multigame product is not the objective.

The idea builds on the cabinet's existing restoration. The marquee lighting retrofit retained the original fixture and cabling; the original ROMs have now been dumped and verified, and replacement EPROMs were acquired to preserve them out of service. A removable modernization interface is a logical extension of that approach.

The concepts below are proposals, not tested or completed designs. As of this date, the replacement EPROMs have not been programmed and no modernization circuit or bank selector has been functionally validated.

## Preservation and design requirements

- Retain the original Nintendo motherboard, CPU/APU, PPU, RF cage, filter boards, wiring harness and cabinet hardware. Preserve the harness as found, including evidence of earlier conversion work.
- Avoid cutting or splicing existing wiring, altering motherboard traces, removing original sockets or drilling new cabinet holes. Any replacement wiring or modified components should belong to the removable prototype.
- Retain the original CRT and power supply rather than discard them. Investigate mounting a spare LCD independently over the existing CRT without loading or modifying the tube or its chassis. Actual fit, clearance and isolation remain to be verified.
- Make each subsystem independently accessible, serviceable, replaceable and testable. Use common connectors, screw terminals, wire and commodity modules where practical.
- Use original Nintendo game hardware rather than replace it with an emulator.

## Modular modernization interface

The first stage is a no-cut diagnostic and power/A/V breakout that connects at the exposed edge connectors on the outside of the original RF cage. The exact connector orientation, pin mapping, rail requirements and current capacity must be verified against the cabinet and documentation before power is applied.

The initial design evolved from an inline pigtail harness with accessible, individually bridgeable conductors. Removing a jumper or disconnecting a terminal would permit isolation, measurement, alternate power injection or signal rerouting without modifying the original harness. A permanently connected dual-row barrier strip is not inherently an isolatable terminal; the selected terminal arrangement must actually provide independent separation where required.

For a proof of concept, the cabinet can be tested with a removable replacement edge-connector harness terminating in screw terminals, with the original cabinet harness disconnected as appropriate. A complete pass-through version and original control-panel interface would require the appropriate mating connectors. A small wood mounting panel, similar in spirit to the original power-supply mounting arrangement, is a practical prototype base for the modules, strain relief and protective covers.

Candidate modules:

| Function | Initial approach |
| --- | --- |
| Power | Existing quality ATX PSU, ATX breakout, verified +5 V/+12 V distribution and separately fused branches; validate connector current capacity, loaded voltages and ground references |
| Auxiliary voltage | Commodity adjustable buck/boost modules (LM2596 and MT3608 on hand); use only if the specific load and voltage requirements justify them and testing demonstrates suitability, including any 24 V coin-counter supply |
| Video | Three-channel analog RGB polarity conversion as needed for the Nintendo output, followed by a GBS-8200 CGA-to-VGA scaler and spare LCD; validate sync, polarity, amplitude and termination |
| Audio | Proper signal-level conversion and separate amplifier module, with existing speaker hum and speaker compatibility evaluated independently |
| Diagnostics | Labeled, insulated and accessible terminals with removable links where isolation or injection is useful |
| Controls | Retain the cabinet controls via a verified mating interface; route the selected game side without modifying the existing control harness |

Parts already available or ordered include 44-pin 3.96 mm female edge connectors, an ATX breakout, terminal strips and miniature screw terminals, perfboard, wire, passive components, transistor stock, buck and boost modules, PAM8403 amplifier modules, 27C256 EPROMs and machined-pin DIP sockets. Existing parts-bin hardware includes suitable candidate ATX supplies, LCDs, a GBS-8200 V4.0 from my 2013-2014 mobile arcade test rig, and mounting/strain-relief hardware. These are prototype resources, not a verified final BOM.

A later revision could consolidate the external functions onto a purpose-designed PCB with a right-angle connector mounting directly to the cage filter board, while keeping the retrofit removable. That is a longer-term objective, not a prerequisite for the prototype.

## Native ROM-socket bank selection

The game-switching idea originated from the December 24 [27C256 substitution research and socket measurements](eprom-programming-notes.md#27c256-replacement-compatibility-research-2026-12-24). The original 2764-class EPROMs are 8 KiB, while the acquired 27C256 devices are 32 KiB. The initial preservation plan was to mirror each original image four times throughout the replacement device. Instead of duplicating the same data indefinitely, the extra address lines present an opportunity to select separate 8 KiB banks while retaining the six original motherboard ROM positions and native Nintendo address decoding.

For each of the six replacement EPROMs, four 8 KiB images corresponding to that same physical socket could occupy the four banks. A13 (pin 26) and A14 (pin 27) would select the same bank across all six devices on a given game side.

| A14 | A13 | Per-device address range |
| --- | --- | --- |
| 0 | 0 | `0x0000-0x1FFF` |
| 0 | 1 | `0x2000-0x3FFF` |
| 1 | 0 | `0x4000-0x5FFF` |
| 1 | 1 | `0x6000-0x7FFF` |

Rather than consolidate program and graphics storage onto a dedicated multigame daughterboard, the proposed design would use higher-capacity replacement EPROMs in each original ROM position, with removable sacrificial socket adapters exposing the additional address inputs to a shared selector harness. The socket measurements on this MDS-01-CPU indicate that pin 26 is apparently unconnected and pin 27 is tied to +5 V. In particular, pin 27 must be isolated from the motherboard connection before A14 can be driven low. Both selector inputs must be held at defined logic levels and the adapter isolation verified before applying power.

The initial experiment requires only two bank-select connections, pull-up resistors and jumpers or manual switches. Bank selection is initially to occur with power off, followed by a fresh boot. No powered switching is assumed safe without a validated reset/selection sequence.

With a compatible CPU and PPU installed on each half of the original board, four banks per side could ultimately provide up to eight selectable game configurations in one cabinet. The first implementation is one side only with the existing RP2C04-0004 PPU; a second CPU and suitable PPU, ROM stock, side routing and correct game-specific DIP settings would be needed for the expanded concept. The original [VS. Super Mario Bros. installation instructions](https://arcarc.xmission.com/PDF_Arcade_Nintendo/VS_Super_Mario_Bros.pdf#page=3) distinguish the UniSystem sub-side setup and its RP2A04 custom IC from the DualSystem main-side setup. The actual installed side and companion socket population must be verified before any second-side experiment; the existing PPU remains undisturbed until there is a demonstrated reason to move it. This is not a proposal to convert the cabinet physically to a DualSystem. Only one game path would be presented to the original UniSystem controls and display at a time.

Compatibility is conditional on the actual game ROM layout, PPU, protection, DIP settings, and gameplay behavior. Titles requiring mapper daughterboards or different memory maps are outside the initial simple bank-selection scope. The external cage interface cannot by itself select the additional EPROM address inputs; a small removable internal selector harness would connect the socket adapters to an external selector.

### Socket middleware: stacked socket pin isolation, 2026-12-28

After recording the initial modernization and bank-selection concept, I independently conceived a low-profile, removable way to intercept selected IC pins using two ordinary DIP sockets rather than a custom PCB or permanent board modification. This specific construction idea came from considering the mechanical and electrical constraints of the existing socket layout, not from referencing another adapter design.

The proposed assembly sandwiches two sacrificial 28-pin machined-pin sockets. The lower socket has only the motherboard-facing legs for the selected signals removed, while the upper contacts remain intact. The corresponding pins on the upper socket are tapped at the interface between the two sockets. All other pins pass straight through to the original motherboard socket.

```text
27C256 replacement EPROM
          |
Upper DIP socket
          |-------- A13 / A14 taps
Lower DIP socket
          |        (motherboard-facing pins 26/27 isolated)
Original Nintendo ROM socket
          |
Original motherboard
```

For this application, the isolated signals are A13 (pin 26) and A14 (pin 27). The latter must be prevented from contacting the motherboard's existing +5 V connection. The tap wires from six adapters would join two common address-select buses per game side. A detachable three-conductor harness (A13, A14 and logic ground) could route through an existing cage opening to a manual or future electronic selector. The original cage, sockets and wiring remain unmodified.

The proposed manual selector uses nominal 10 kΩ pull-ups to the board's +5 V on the internal harness, with the external switches selecting ground. Keeping those pull-ups inside the cage would establish a default high/high bank when the external selector is unplugged, provided the internal harness remains connected. No external supply is necessary for this passive selector. Initial operation remains power-off selection followed by a fresh boot.

The broader design principle is a removable IC-socket middleware layer: isolate, expose and optionally reroute individual pins without altering the host PCB or original IC. The same approach may be useful for other vintage hardware, diagnostic taps and higher-capacity ROM substitutions. A purpose-designed interposer PCB could follow if the socket-sandwich prototype proves mechanically or electrically impractical.

Before applying power, verify that the chosen socket construction actually allows removal of the lower legs without damaging the retained contacts. Confirm continuity on all 26 unaffected pins, isolation of both intercepted signals from the corresponding motherboard contacts, absence of adjacent-pin shorts, correct bias levels, sufficient cage clearance, and strain relief for the tap wires. Only expendable adapters and replacement EPROMs are involved. This is an independent conceptual refinement, not a tested assembly or a claim of general invention.

## Independent development and related prior art

The design was conceived from the existing EPROM substitution work before reviewing commercial multigame implementations. Bank switching is an established engineering technique; no claim of inventing it, being the first to apply it to this platform, or of commercial exclusivity is made.

A subsequent literature and product search found related projects that demonstrate the broader feasibility of multigame operation on original Nintendo hardware:

- [HighScoreSaves Nintendo VS multigame kits](https://www.highscoresaves.com/Free-Play-and-High-Score-Save-Kits/vs-Nintendo-Multigame/) and the [published installation guide](https://www.highscoresaves.com/media/57/7a/d8/1755357465/Nintendo%20VS%20Red%20Tent%20Dual%20Screen%20Multigame%20Kit%20Install%20Guide%20compressed.pdf#page=7) describe consolidating the four program and two graphics ROMs into two larger devices on a dedicated daughtercard.
- [Nintendo Multi VS Lite discussion](https://forums.arcade-museum.com/threads/newbie-red-tent-owner.479711/) documents a multigame kit for titles that use the standard motherboard ROM sockets.
- [Nintendo VS Switcher review, 2008](https://forums.arcade-museum.com/threads/review-nintendo-vs-switcher.47993/) and the [VS Interchanger](https://www.ebay.com/itm/237200150343) illustrate selecting between populated motherboard halves without requiring a second cabinet.
- [Vector Labs VS selector](https://www.vector-labs.com/index_vs_selector.html) selects between multiple physical game motherboards.
- [Goonies/Gradius switcher discussion](https://forums.arcade-museum.com/threads/vs-goonies-live-stream-friday-night-3-13-20.467297/) documents switching games on an existing game-specific Nintendo daughterboard.

I have not located a documented implementation matching the proposed six individual 27C256 devices, original motherboard socket layout and shared removable address selector. That is a limited research finding, not proof that no such implementation exists. The commercial products are useful prior art and potential complementary solutions; this project is independently designed around preservation and modernization, not a reproduction of their hardware.

## Initial validation sequence

1. Validate replacement EPROMs with four copies of each verified original image and verify each full-device readback and bank before installing.
2. Independently validate the cabinet's power rails, signal conversion and grounding before controlled runtime testing with the SMB replacement ROMs.
3. Build reversible adapters and test a defined A13 selection while retaining A14 high. Confirm that identical banks boot consistently before attempting different compatible game images.
4. Isolate A14 as required and test all four banks, with power off between selections. Record actual results against the PPU and DIP configuration.
5. Evaluate the second motherboard half, independent bank selection, and no-cut control/video/audio routing. A future controller could coordinate bank and side selection with a safe reset or reboot.
6. Integrate only validated modules into the removable mounting assembly; consider an integrated PCB after the prototype and community feedback establish the requirements.

Publication and collaboration can begin with the independent concept and measured results. PCB layout, firmware, a final BOM, licensing and any distribution of assembled hardware remain future decisions.

## 2026-12-30 - P0 multibank image generation and software smoke test

The first four-game reference build has been generated for the original SUB-side `RP2C04-0004` configuration. VS. Tetris was deferred to a later experiment because it uses four rather than six ROMs; using only native six-ROM sets removes missing-socket padding and associated uncertainty from the initial hardware test.

| Bank | A14 (pin 27) | A13 (pin 26) | Game / set |
| --- | --- | --- | --- |
| 0 | 0 | 0 | VS. Super Mario Bros. (Set E Rev 4, `suprmrio`) |
| 1 | 0 | 1 | VS. Ice Climber (`iceclimb`) |
| 2 | 1 | 0 | VS. Excitebike, Japan (`excitebkj`) |
| 3 | 1 | 1 | VS. Clu Clu Land (`cluclu`) |

For reproducibility, a separate MAME-named `suprmrio.zip` was created from the six verified original cabinet dumps. All six members match the original preservation SHA-256 hashes and the MAME Set E Rev 4 reference SHA-1 and CRC32 values. The original backup remains unchanged.

A PowerShell ROM-bank builder was developed to select compatible sets, verify the original 8192-byte members and concatenate corresponding socket-specific data into six 32768-byte programming images, one for each of 6A-6D and 8A-8B. It records the bank plan, input and output hashes, and supports post-programming readback verification.

Software smoke tests passed using PowerShell 7.6.10:

- Parser, synthetic self-test, catalogue and build completed successfully without script corrections.
- All six output images were exactly 32768 bytes; all 24 bank slices independently matched their source ROMs and documented MAME identities.
- Simulated readback verification passed for all six images. An intentional one-byte corruption in 6C, bank 2 was correctly detected and returned a failure exit code.
- The six archived outputs were retrieved and verified byte-for-byte against the generated images. The reference build, manifests and test logs are retained.

Physical replacement EPROM programming, full-device readback, adapter continuity and isolation, defined A13/A14 selection, power validation and cabinet boot testing remain pending. Software validation establishes image integrity, not electrical compatibility or successful operation of the bank selector.

## 2026-12-30 - MAME logical bank-selection validation

A separate emulation experiment was created to exercise the exact six complete 27C256 programming images before applying power to the cabinet. A stock MAME 0.276 VS. UniSystem instance used the existing RP2C04-0004 configuration. A Lua selector read the six unchanged 32768-byte images, projected the selected 8192-byte window of each device into the native PRG/CHR memory regions, read back every byte and requested a soft reset. The native CHR banking behavior was retained. A Python launcher independently validated source identities, complete image hashes, all 24 slices, the installed MAME ROM definitions, native ROM audits and ordered selection/readback logs.

This models the logical result of two shared address bits, not the electrical behavior of the socket adapters, address buses, bus contention, reset circuitry or a cold power cycle. The cabinet, original EPROMs and original PPU were not involved. Native boot archives were staged temporarily from the existing verified local collection.

### First reference build: Ice Climber B-1 input diagnostic

The first build used the bank order recorded above, with `iceclimb` (IC4-4 B-1) in bank 1. An initial launcher invocation exposed a MAME command-line spelling error (`-ini_path` should be `-inipath`); a separately retained corrected launcher was used for live testing.

- Four matched-driver boots passed.
- The single-instance cycle 0, 1, 2, 3, 0 completed all 54 emulated slice readbacks across matched and shared-instance tests, but Ice Climber produced a blank display in the shared SMB instance. Repeating at 1800 rather than 600 frames reproduced the failure.
- The [MAME 0.276 VS driver](https://github.com/mamedev/mame/blob/mame0276/src/mame/nintendo/vsnes.cpp) assigns IC4-4 B-1 the `iceclmbj` input definition. It differs from the SMB definition at serialized controller bit mask `0x08` on both input ports.
- A separately retained diagnostic Lua copy asserted those two bits for bank 1 only. The full cycle then produced five recognizable screens, with 30/30 slice readbacks passing. No ROM bytes were changed. This establishes an input-model dependency in the emulator, not an electrical diagnosis of the original cabinet.

A [documented Nintendo C-062-44P-EX-01 conversion interface](https://forums.arcade-museum.com/threads/nintendo-c-062-44p-ex-01-documented.395161/) reportedly grounds Select 2 and Select 4. This is a plausible historical explanation for the B-1 configuration dependency, not proof of the exact circuit required on this MDS-01-CPU. The [standard VS P2 connector reference](https://mikesarcade.com/cgi-bin/spies.cgi?action=url&page=VS_System.html&type=pinout) identifies the SUB-side Select 2 and Select 4 contacts as 9 and 11 (MAIN-side K and M). No physical signals were grounded or modified.

The original software build and diagnostic results have been retained as a useful partial pass. There was no reason to change historical ROM contents or add control switching to the prototype without testing a simpler alternative.

### Alternate Ice Climber build: preferred P0 candidate

Historical reference: this was the preferred candidate at this stage. It is retained independently and superseded by the Tetris build described below.

The alternate Ice Climber set `iceclimba` (IC4-4 ?, distinct from B-1) uses the ordinary input definition in the same MAME driver. The unmodified PowerShell builder was rerun with bank 1 explicitly changed to that set. The original P0 build remains independently preserved.

| Bank | A14 | A13 | Set | Per-device offset |
| --- | --- | --- | --- | --- |
| 0 | 0 | 0 | `suprmrio` (verified original Set E Rev 4) | `0x0000` |
| 1 | 0 | 1 | `iceclimba` (alternate IC4-4 ?) | `0x2000` |
| 2 | 1 | 0 | `excitebkj` (EB4-4 A) | `0x4000` |
| 3 | 1 | 1 | `cluclu` | `0x6000` |

- Six image SHA-256 checks, 24 independently verified source slices, MAME XML identity checks, native ROM audits and simulated readback passed. The negative readback test correctly identified corruption in 6C, bank 2.
- Only the four PRG slices in bank 1 changed. Banks 0, 2 and 3 are byte-for-byte identical to the first build, and both entire CHR images are identical (20/24 slices unchanged). The verified original SMB data remains preserved in bank 0.
- Eight matched boots and 20 forward/reverse shared-instance selections at both 600 and 1800 frames produced recognizable screens with coherent colors. No protection-bit override or per-bank input remapping was used.
- All four entered actual gameplay using ordinary coin, start, joystick and action-button inputs in both matched and shared-driver contexts. All four remained playable after switching away and returning. MAME's player labels differ between the SMB and other drivers; physical-equivalent ports were tested without per-bank remapping.
- The tests comprised 23 completed MAME cases, 306 successful emulated 8 KiB slice readbacks, 540 real screenshots and 924 logged input transitions. The illustrated report, complete logs, scripts/diffs, manifests and evidence are retained privately.

Select observations:

| Game | Demonstrated | Not independently established |
| --- | --- | --- |
| VS. Super Mario Bros. | Coin/start, horizontal movement, A jump, scrolling and return to gameplay | B running-speed difference from walking |
| VS. Ice Climber (alternate) | Mountain selection, movement, jumping, return to gameplay | Independent B attack impact |
| VS. Excitebike | Race entry, lane changes, acceleration/score progression, return | Airborne bike pitch |
| VS. Clu Clu Land | Gameplay after timing retry, path changes, progress, A wave and return | Independent B action |

Overall status is **PARTIAL PASS against exhaustive control validation; PASS for the logical two-bit bank-selection engineering objective under emulation.** The alternate build is the preferred P0 programming candidate, with no evidence presently warranting additional bank-dependent control circuitry. Two-player operation, exact physical input mapping, DIP settings, electrical isolation, power-off selection and full-chip programmer readback remain hardware-stage requirements.

Verified SHA-256 references for the alternate 32768-byte images:

| Socket | SHA-256 |
| --- | --- |
| 6A | `a6774171d553904b9ceef66b597764758357378f2c3f8a2e511a002257814e63` |
| 6B | `5227c7d414aeae23714bd0a013c4eb1d5990b9b5a6d05e43b3e0f399f3835458` |
| 6C | `ef22b58de9e6e0dbb8b58400b2b4c994dad629d54bfc7d1d75e3fbae818772d8` |
| 6D | `53eba382764707b6be57eff78c5215e719f7dcec41a1431f144acb48587e3a69` |
| 8A | `2b860263d5d4b7ae402b84d675dfc10de16d4b45a217be2c7e206b30ad84de65` |
| 8B | `3f5d063f8c8ae060856f85fb415f8201152089ed05e121e6788bc85bb8432e18` |

### Extended compatibility experiment (in progress)

Historical experiment plan, subsequently completed; see the results below.

The successful four-game reference creates a control group for deliberately testing edge cases in software before designing additional hardware. A separate experimental build is planned with `suprmrio` (bank 0), `vstetris` (bank 1), `btlecity` (bank 2) and `starlstr` (bank 3). These three additional games use the normal VS driver but support multiple PPUs through their game-specific DIP configuration. See [alternate PPU and missing-ROM research](vs-rom-ppu-compatibility.md#2026-12-30---extended-compatibility-research).

The test holds the emulated PPU fixed at RP2C04-0004, compares native-driver references with fixed-DIP and separately labeled bank-dependent DIP diagnostics, and investigates Tetris's two absent socket positions through independent 0x00/0xFF padding and CHR mirroring variants. Additional six-ROM mismatched-palette titles may be used to distinguish color errors from boot or gameplay failures. Mapper-dependent and DualSystem titles remain separate architectural research.

No extended experiment results are asserted yet. The preferred four-game alternate build is unchanged; no physical replacement EPROM programming or cabinet hardware validation has occurred.

## 2026-12-30 - Final P0 Tetris candidate and emulation validation

**PASS for the intended P0 architecture under emulation.** The preferred software candidate now consists of SMB, alternate Ice Climber, Japan Excitebike and Tetris, with one fixed RP2C04-0004 PPU, one fixed logical DIP value of `0xD0`, six 27C256 images and the two common A13/A14 bank-selection signals. No bank-dependent palette, protection or control overrides were necessary. This supersedes the Clu Clu Land reference as the preferred candidate; both earlier builds and their evidence remain preserved.

| Bank | A14 (pin 27) | A13 (pin 26) | Set | Per-device offset |
| --- | --- | --- | --- | --- |
| 0 | 0 | 0 | `suprmrio` (Set E Rev 4) | `0x0000` |
| 1 | 0 | 1 | `iceclimba` (alternate IC4-4 ?) | `0x2000` |
| 2 | 1 | 0 | `excitebkj` (Japan) | `0x4000` |
| 3 | 1 | 1 | `vstetris` (Variant A: FF/FF) | `0x6000` |

### Tetris missing-ROM population experiment

The native four-ROM set populates 6A, 6B, 6C and 8B. The expanded six-device layout requires a decision for 6D (PRG at `$8000-$9FFF`) and 8A (upper 8 KiB CHR). Six independently assembled variants were evaluated at fixed RP2C04-0004 / `0xD0`.

| Variant | 6D | 8A | Emulation result |
| --- | --- | --- | --- |
| A | FF | FF | PASS; selected |
| B | 00 | 00 | PASS |
| C | FF | Mirror 8B | PASS |
| D | 00 | Mirror 8B | PASS |
| E | 00 | FF | PASS |
| F | FF | 00 | PASS |

All variants booted, displayed native-consistent colors, accepted controls and progressed in the controlled gameplay test. All 22 sampled RGB frame hashes matched across the six variants. Read-only traces for native Tetris, A and C logged no reads in `$8000-$9FFF`, 3,582 writes to `$4016` with bit 2 low, none with it high, and only CHR bank entry 0 during the traced paths.

The native MAME Tetris CHR region is 8 KiB; its bank selection wraps to the first bank. The shared six-ROM SMB model exposes 16 KiB and would instead select the second half if bit 2 were asserted. Mirroring 8B into 8A would reproduce the native wrap in that model, but no tested path required it. Variant A is selected because the unmodified builder already generates FF padding with `-AllowPartial`, the variants were indistinguishable under the tested conditions, and the extended Tetris run directly demonstrated progression through 58 cleared lines. Variant C remains a separately tested alternative if later evidence establishes a need for mirroring. None of these data choices is electrically equivalent to an unpopulated socket.

### Final image generation and integrity

The original PowerShell builder (7.6.10, SHA-256 `1e12eb636d6eec7ad5c991219174bb7c2f265513ba1f655df6356f22a1933ee4`) passed parser, SelfTest, Catalog and Build without modification. All six images are 32768 bytes. All 18 slices in banks 0-2 are unchanged relative to the alternate Ice Climber reference; the six bank-3 slices match the prior extended Tetris Variant A build. Of the 24 slices, 22 are historical ROM data and two are explicitly synthetic FF padding. Source integrity, MAME XML identity checks and native audits passed. The simulated readback passed 6/6 devices. A disposable one-byte corruption at 6C offset `0x6123` was correctly identified in bank 3 with exit code 1.

| Socket | SHA-256 (preferred 32768-byte images) |
| --- | --- |
| 6A | `c1cee0307fd70d8334da112f39375c18fc011a10a0b1d8b065d94da3038de9dd` |
| 6B | `47bd803bbcf7f0ca771e9dccd1239396e9a1401267a6c5c73f1c1eda4758c441` |
| 6C | `9cac7921341c7ea776a7bf645ffaf0712d6719d67ca6091024cbe5ea4a7b61a4` |
| 6D | `284a2cbaa7909a724253183df504e37cd2b82fbd0daafa6630483f5247eb9457` |
| 8A | `a6eb2aefc342c5d2bd12eb7ad9346125a1d8a26096e1925c314949a514556912` |
| 8B | `a99d54f4c98e718d31f66ff5950c3fbb1ccc808a371677b0fe3f5edd156e6572` |

### Fixed PPU, DIP and gameplay validation

Stock MAME 0.276 shared-instance tests held the RP2C04-0004 palette constant. Forward (0,1,2,3,0) and reverse (0,3,2,1,0) cycles at 600 and 1800 frames were executed at fixed logical DIPs `0x10`, `0xD0` and `0xF0` (12 five-selection cycles, 360 slice readbacks). All 60 selections produced recognizable title/attract screens; only `0xD0` produced correct colors in all four games. An extended shared-instance `0xD0` sequence (0,1,2,3,0,3,2,1,0) at 2400 frames per selection successfully returned to active gameplay in each bank, with 54/54 slice readbacks. No per-bank DIP changes or special B-1 controller bits were asserted.

| Game | Demonstrated with ordinary controls | Remaining scope limits |
| --- | --- | --- |
| SMB | Movement, jumping, scrolling and running faster than walking from identical initial frames (18 pixels more scroll after 60 frames with B) | Full World 1-1 completion not tested |
| Ice Climber (alternate) | Movement, jump, hammer animation, block debris/removal and upward progression | Separate enemy-hit attribution and full stage completion inconclusive |
| Excitebike (Japan) | Lane changes, acceleration, turbo, ramps and completed Challenge 1 in 50.46 seconds, score 2995 | Independent airborne pitch effect not isolated |
| Tetris | Movement, both rotations, soft drop, piece locking and line clearing; 58 lines, level 6, score 11,006 at frame 15000 | Remaining levels and other game paths not exhaustively tested |

The extended Tetris controller used only displayed screen pixels to choose placements, emitting ordinary joystick and button inputs. It did not inspect or modify game memory or alter ROM, PPU or DIP behavior. Player labels differ between stock SMB and other native drivers; the fixed shared test exercised the same physical-equivalent controller ports without bank-specific remapping. Two-player behavior has not been established.

The broader palette sweep completed all 56 combinations of seven games and eight fixed whole-DIP values, with all cases booting, reaching attract mode and entering gameplay; 36/56 matched native-reference title RGB hashes. No unexpected boot failures or corrupt graphics were observed. The [complete palette matrix, selector mappings and shared gameplay DIP implications](vs-rom-ppu-compatibility.md#2026-12-30---completed-fixed-ppu-palette-matrix) are retained separately as a compatibility reference.

The final validation includes 82 completed MAME cases, 786 successful emulated slice readbacks, 276 successful exact DIP readbacks, 3,141 real emulator screenshots, 5,967 logged ordinary input transitions, a 31-page illustrated report, and raw logs, manifests, machine-readable compatibility/control matrices and reproduction scripts. The recommended programming images and evidence were retained separately and verified after upload/download; original archives and earlier builds are unchanged.

### Physical P0 remains pending

The software result supports retaining the original two-bit architecture. It is not a physical cabinet PASS. Actual EPROM programming with the correct device profile, independent readback, socket-adapter continuity/isolation, defined address levels, power-off bank changes, verified power and grounding, DIP-bank numbering/polarity and functional cabinet boot/control tests are still required. The emulator's soft reset and memory projection do not validate electrical contention, reset/power sequencing, timing, floating buses, installed FF-filled chip behavior or undocumented hardware paths. The original SMB backup and earlier six-ROM images remain available as independent controls for the staged hardware validation sequence.

## 2026-12-31 - P0 hardware-stage decision

Software experimentation is complete for the current session. An independent [Side Quest 01 architectural compatibility survey](side-quest-01-architectural-compatibility.md) tested 33 additional game sets without modifying the preferred P0 images. Its findings are separate from the prototype and do not require changes to the validated two-bit architecture.

The decision is to skip an intermediate physical Clu Clu Land build. Retain that six-ROM reference and its manifests for comparison, but proceed directly with the six already verified Tetris Variant A (FF/FF) programming images listed above. Bank 0 contains the verified original SMB data and serves as the initial runtime control within this build; banks 1-3 are alternate Ice Climber, Japan Excitebike and Tetris. No separate Clu Clu Land burn is required.

Next work: confirm the six candidate images against their recorded SHA-256 hashes; program the replacement EPROMs using the verified device profile, then independently dump and verify all six physical devices and 24 bank slices. Confirm the removable socket interface, defined A13/A14 levels and required electrical isolation, verified power and grounding, and actual DIP numbering/polarity before cabinet startup. Begin with bank 0 and select/test the remaining banks with power off between selections. Record actual hardware behavior; do not treat a software PASS as an electrical PASS. Original chips, PPU and earlier software artifacts remain preserved.

This is the selected next hardware workflow, not a record of completed programming or cabinet operation.

## 2026-12-31 - Physical programming PASS and breakout priority

The preferred Tetris Variant A six-image build was programmed successfully into six 27C256-family EPROMs. Each device was independently read back and the uploaded 32768-byte dump compared against the corresponding reference SHA-256. All six matched exactly (192 KiB total, 24 bank slices covered by full-image hashes). No intermediate Clu Clu Land hardware burn was performed. The [physical programming and readback record](eprom-programming-notes.md#2026-12-31---p0-replacement-eprom-programming-and-physical-readback) contains the device-by-device results.

The next hardware task is the removable P1 44-contact power and A/V breakout, independently validating the ATX supply, power distribution and grounding, RGB conditioning, GBS-8200/LCD interface and audio as needed while bypassing and retaining the original power supply and CRT. P2/control routing will be retained or separately validated as appropriate. The programmed EPROMs will remain out of circuit until the power and breakout path and socket-adapter isolation are checked. The initial runtime test remains SMB bank 0, followed by power-off selection of the remaining banks. Physical programming/readback PASS does not establish electrical compatibility or cabinet runtime PASS.

## 2027-01-01 - Side Quests 02 and 02B: 27C512 eight-bank feasibility

**PARTIAL PASS overall; PASS for the logical eight-bank selection architecture.** These independent software-only experiments extend the original 27C256 concept to six 65536-byte images per fully populated side, each containing eight aligned 8192-byte windows. The intended additional selector is A15, alongside A13 and A14. Stock MAME 0.276 was used with the fixed `smgolf` RP2A03/RP2C04-0002 host; the harness projected selected socket windows into one emulated machine, independently verified the bytes and requested a fresh reset. This is not an electrical test or a demonstration of physical hot switching.

| Bank | A15 A14 A13 | Per-device offset | VS. System set |
| --- | --- | --- | --- |
| 0 | 000 | `0x0000` | `smgolf` (Men's Golf) |
| 1 | 001 | `0x2000` | `ladygolf` (Ladies Golf) |
| 2 | 010 | `0x4000` | `nvs_machrider` (Mach Rider Endurance) |
| 3 | 011 | `0x6000` | `vssoccer` (Soccer) |
| 4 | 100 | `0x8000` | `btlecity` (Battle City) |
| 5 | 101 | `0xA000` | `starlstr` (Star Luster) |
| 6 | 110 | `0xC000` | `vsslalom` (Slalom) |
| 7 | 111 | `0xE000` | `vstetris` (02 alternate) or From Below VS beta 0.10.0 (02B) |

### Side Quest 02: Tetris alternate

The intended homebrew eighth game was initially unavailable, so the explicitly labeled Tetris alternate was tested instead. Six 65536-byte images and all 48 slices passed independent source validation, as did simulated readback and deliberate single-byte corruption detection. All 56 directed distinct-bank transitions passed. The selection fault tests deliberately forced A15 low/high and exchanged A15/A13; all 12 expected bank aliases were detected, not treated as successful requested selections.

The test held the actual emulated RP2C04-0002 palette constant and used ordinary cabinet-equivalent inputs. Seven titles had correct palettes and active gameplay at logical `0x60` and `0x64`. Tetris was playable but had incorrect colors at either setting; `0x40` or `0x44` corrected Tetris and broke Star Luster's palette. Battle City had correct colors at all four settings. Slalom qualified with 1.74 seconds remaining using only ordinary joystick directions, then advanced to Cotton Candy. This establishes bounded usability of standard controls under emulation, not physical ski-control equivalence or completion of every game.

| Validation | Outcome |
| --- | --- |
| MAME native audits | 8/8 |
| Full images and slices | 6/6 images; 48/48 slices |
| Directed transitions | 56/56 |
| Deliberate A15 fault aliases | 12/12 detected |
| Fixed `0x60` / `0x64` | 8 playable; 7 correct palettes |
| Audio | Not measured in Side Quest 02; documented DIP semantics only |

The retained evidence consists of 46 completed MAME runs, 174 selections, 1044 slice readbacks, 1814 screenshots, 3142 ordinary input events, a 26-page illustrated report, the DIP matrix, logs and scripts. All 29 uploaded deliverables were independently downloaded and SHA-256 verified.

### Side Quest 02B: From Below

The corrected developer-supplied From Below VS beta 0.10.0 archive was subsequently available for testing. Its archive SHA-256 is `c3f7d94844120f1e70921ce5eff6f65881c890e78a28f14582342775c92063ce`. ZIP validation passed all 13 members. Its 32 KiB PRG and 8 KiB CHR payload matches the supplied raw image and five author-supplied EPROM parts. The original NES 2.0 file was independently executed in Mesen libretro 0.9.9, then its supplied EPROM parts were tested using the same stock MAME 0.276 fixed-0002 host. There was no native MAME From Below driver assumed, no ROM patch and no emulator executable modification.

Bank 7 was replaced while banks 0-6 remained unchanged (42/42 slices). All 48 slices and six images passed independent verification. The 8A slot is explicit FF padding, not an additional author ROM or an electrical equivalent of an empty socket. The simulated single-byte corruption at 6C offset `0xE123` correctly identified bank 7. All 56 directed transitions passed again; 151 selections and 906 readbacks (including the 24 fault selections) reproduced all 12 expected aliases.

| Logical DIP | From Below palette | Music | Effects | Common correct-palette setting for all eight |
| --- | --- | --- | --- | --- |
| `0x04` | Correct | Enabled | Enabled | No |
| `0x24` | Correct | Disabled | Enabled | No |
| `0x44` | Correct | Enabled | Disabled | No |
| `0x60` | Wrong | Disabled | Disabled | No |
| `0x64`- `0x67` | Correct | Disabled | Disabled | Yes |

The documented palette and audio fields are different from those used by the native VS titles. Star Luster needs `(DIP & 0xE0) == 0x60`, Battle City needs `(DIP & 0xC0) == 0x40`, and From Below requires `(DIP & 0x1C) == 0x04` for 0002. The intersection is exactly `0x64` through `0x67`; bits `0x20` (music disable) and `0x40` (effects disable) are necessarily set. The complete 256-value matrix enumerated documented logic, while 20 distinct whole-byte values were actually tested in 27 successful MAME runs. This is not a claim that all 256 values were executed.

All four common settings were tested and had zero nonzero audio samples. The 0x64 extended gameplay run also produced entirely zero PCM samples over 159.72 seconds; the matching 0x04 run had nonzero audio. Ordinary joystick/buttons alone cleared 40 lines, reached level 4 and scored 7120 at both settings. Game-over and restart were verified, as were both drop actions, lateral movement and A rotation; two-player behavior and independent B rotation were not established.

| Socket | SHA-256 (experimental From Below 65536-byte images) |
| --- | --- |
| 6A | `b8861f84064034c24be6068738ec3b0531f6b8565eb1b6d8a29ea201aabd4f28` |
| 6B | `04f032612cbfdf818c188112c5d5693dde593fcef056cbe5881ce79325a78bf3` |
| 6C | `b67b8c9ad10bf3a2b477f07c8be06908c4fd7aee70d5d18477fb0a2bd7ad2dad` |
| 6D | `855e27751e39607efc22bf12a7702ad677063ded594f5c2c4190cd0a50223ff9` |
| 8A | `486b4b6987ba87ee6ae8d2a7d182e687b8b10369d5282142ed7da3a65f724dbc` |
| 8B | `0ca24957767bbbff40fad9efefaa7653846d112473777b84aae98b1b2bab02b2` |

The illustrated report, 256-value matrix, raw evidence, reproducible scripts and experimental image sets remain separate from P0. All 30 uploaded evidence files were independently downloaded and SHA-256 verified. The verified original source collection and earlier experimental artifacts remain unchanged.

### Implications for a later hardware revision

| Configuration | Eight playable | All correct palettes | Common fixed DIP limitation |
| --- | --- | --- | --- |
| Tetris alternate | Yes | No | Tetris wrong colors at `0x60/0x64`; Star Luster wrong at `0x40/0x44`. Audio was not independently measured in this experiment. |
| From Below | Yes | Yes | From Below is entirely silent at every common correct-palette setting, `0x64-0x67`. |

Keep both reference builds. Neither is an unconditional eight-game functional PASS. The common-DIP conflict is not a capacity or address-selection failure. The logical Tetris selector difference (`0x60` vs `0x40`) involves one bit; From Below (`0x64` vs `0x04`) involves two. A future reversible bank-dependent DIP interface could investigate resolving those differences using the existing bank selection, but no such circuit is designed or validated here. The fixed-DIP design remains preferable for minimum complexity.

The 27C512 is not interchangeable with the 27C256 socket middleware as wired: the TMS27C256 uses pin 1 for VPP, whereas the ST M27C512 uses pin 1 as A15 and pin 22 as G/VPP (output enable during reads). Pin 1 must be independently checked and isolated from any board or VPP supply connection before an A15 selector is driven. Pins 26/27 remain A13/A14, with the already documented board-side A14 connection requiring isolation. Confirm exact purchased part, device pinout, programmer profile, timing, power/ground, socket clearance and logic levels before physical implementation. A15 is separate from the existing 27C256 VPP connection; do not apply an A15 selector to the P0 devices. A separate-side PPU/CPU population, selector, DIP, power, reset, inter-CPU behavior and cabinet routing are also unverified. Physical bank changes remain power-off pending validated safe reset/inhibit hardware.

This research is complete at the logical architecture level. No 27C512 devices or PPU hardware were programmed or tested, no new physical purchase or implementation is required for P0, and the existing physically readback-verified 27C256 images and planned P1 breakout are unchanged.

References: [MAME 0.276 VS driver](https://github.com/mamedev/mame/blob/mame0276/src/mame/nintendo/vsnes.cpp); [From Below VS corrected beta](https://mhughson.itch.io/from-below/devlog/212810/vs-system-beta-0100-critical-fix); [developer's VS porting notes](https://www.matthughson.com/2021/02/18/converting-an-nes-game-to-a-vs-system-game/); [TI TMS27C256 datasheet](https://deramp.com/downloads/mfe_archive/050-Component%20Specifications/Texas%20Instruments/Memory%20Components/TI%20TMS27C256.pdf); [ST M27C512 datasheet](https://www.mantech.co.za/Datasheets/Products/M27C512_ST.pdf). Private source ROMs, programming artifacts and evidence are retained separately.

## 2027-01-01 - Side Quests 03 and 03B: NES conversion and hardware fidelity

This is a separate feasibility study of NES-to-VS ROM layout conversion on a fixed 2C03-family RGB PPU host. It does not replace the original RP2C04-0004 four-bank P0 or the separate RP2C04-0002 experiments. The objective is to determine whether original NES games can share the existing six-ROM motherboard architecture with minimal reversible hardware, not to reproduce an NES cartridge mapper or alter the game code. All tests here are emulation; the conditional images are not approved for physical programming.

### Side Quest 03: ROM layout and shared-host feasibility

The conversion study completed 160 primary classic/PPU tests and 58 homebrew MAME tests, plus independent native baselines. All 48 source slices in the six conditional 64 KiB EPROM images were verified. The 2C03-family palette was the preferred match for the NES classics; all four 2C04 variants produced incorrect NES colors.

The following eight classics operated under one conditional shared host using simulated NES Start inputs: Donkey Kong, Donkey Kong Jr., Donkey Kong 3, Mario Bros., Popeye, Kung Fu, Dig Dug II and Lode Runner. All 56 directed transitions and 16 active return visits passed. The Start diagnostic modeled the fourth serial controller bit (mask `0x08` in a latched controller byte, returned through CPU D0); it was not a change to the game code. The initial result was a PARTIAL PASS because the controller interface, watchdog and nametable behavior were not yet demonstrated as stock-hardware equivalents.

Dig Dug and Devil World required horizontal nametable mirroring to correct graphics; Dig Dug II did not. The two Japanese Devil World revisions behaved identically in the tested conditions, while the European revision introduces PAL timing differences. LAN Master, Thwaite and Micro Mages entered gameplay using ordinary modeled cabinet controls, subject to the additional watchdog, rendering and mapper checks below. The original files and P0 remained unchanged. The illustrated 22-page report, conditional images and full evidence were retained separately; all 39 uploaded files were independently downloaded and SHA-256 verified.

### Side Quest 03B: P2 controller interface

Nintendo's wiring and motherboard schematics have a documented discrepancy in the ordering of the four numbered Select inputs. The motherboard interpretation places controller Select/Start pairs on adjacent contacts; the harness labels instead list the four inputs sequentially. The numbered contacts are for the SUB/single-monitor signal group; the corresponding lettered contacts are the other side, not interchangeable parallel inputs.

| P2 contact (number / opposite side) | Harness label | Motherboard label | Proposed NES function on numbered contact |
| --- | --- | --- | --- |
| 8 / J | Select 1 | Select 1 | NES P1 Select, third serial read of `$4016` |
| 9 / K | Select 2 | Select 3 | NES P1 Start, fourth serial read of `$4016` |
| 10 / L | Select 3 | Select 2 | NES P2 Select, third serial read of `$4017` |
| 11 / M | Select 4 | Select 4 | NES P2 Start, fourth serial read of `$4017` |

The schematic-supported mapping passed 274/274 observed modeled control cases, including actual simultaneous two-player Mario Bros. gameplay. The proposed interface is a passive removable P2 breakout exposing all four numbered inputs and ground (P2 1 or 18, after verifying actual orientation and continuity). After verifying input polarity, momentary switches can be used for the otherwise unexposed Start functions. No shift-register fabrication or bank-specific input circuit is indicated by these tests. Verify the exact contact-to-bit mapping, physical left/right control orientation, active-low closure behavior and existing harness routing on the MDS-01-CPU before making the final connections; do not bridge the numbered and lettered sides. The P2 connection is distinct from the 44-contact P1 power/A/V harness.

### Side Quest 03B: modeled watchdog and extended gameplay

On the real VS. motherboard, the secondary CPU must periodically read `$4017` to retrigger a watchdog of approximately 1.2 seconds. The documented circuit uses the 5B gate output to retrigger one half of the dual 74LS123 at 1J (pin 10); the other half produces a reset pulse affecting both CPUs and PPUs. A previous emulation host did not enforce this secondary-side behavior. The separate diagnostic counts genuine CPU-originated reads and models a timeout rather than interpreting debugger inspection or synthetic reads as watchdog service.

19 completed gameplay/watchdog runs showed all eight classics playable with working audio at the nominal modeled 1,200 ms timeout. In the longer exact-watchdog runs, approximately 210-230 emulated seconds were captured per title, with zero expirations at the nominal timeout.

| Title | Worst confirmed genuine `$4017` polling gap (ms) |
| --- | ---: |
| Donkey Kong | 17.161 |
| Donkey Kong Jr. | 17.115 |
| Donkey Kong 3 | 33.809 |
| Mario Bros. | 50.099 |
| Popeye | 17.260 |
| Kung Fu | 25.822 |
| Dig Dug II | 135.857 |
| Lode Runner | 748.622 |

Lode Runner reset at 500 ms but passed tests at 750, 1,000, 1,200 and 1,500 ms and with the diagnostic disabled. Its worst recorded gap leaves 451.378 ms of headroom against the nominal 1,200 ms threshold; the 750 ms result has very little margin. Real timing tolerances and longer execution paths remain unverified.

Retain the original watchdog for the eight classics. LAN Master did not read `$4017` in the observed test and is excluded from the intact-watchdog configuration. A switchable timeout extension or isolated artificial retrigger source at the watchdog input could be investigated for otherwise incompatible titles, but there is no validated circuit or present justification for overriding the watchdog on the eight-classic build. Do not drive the existing push-pull logic output in parallel with a timer or hold the shared reset line inactive; preserve the existing reset generator and power-on behavior.

**Endurance status:** PARTIAL PASS. The full-duration supplement (15 minutes active gameplay plus 10 minutes idle per title) is still running as of this entry. The shorter runs and polling gap figures above are completed evidence, not a claim that all eight 25-minute tests have passed.

### Side Quest 03B: bank transition and reset fidelity

26 completed switching runs covered all 56 directed transitions and 1,644/1,644 logical ROM readbacks. Uncontrolled live switching caused crashes and persistent SRAM changes even when a subsequent reset restored the title. A successful return to the title screen therefore does not prove that stale or corrupted RAM state is absent.

For the initial physical test, change banks with power off. A later live selector must assert the verified shared reset before changing A13/A14/A15, hold reset throughout contact bounce or address skew, and release it only after the address levels stabilize. The exact reset assertion path, duration, logic polarity, power sequencing and electrical timing limits require bench validation on the actual board. Do not perform uncontrolled live switching on the physical board. The existing socket middleware isolation principle remains applicable; pin 1 is A15 on the M27C512 but VPP on the P0 27C256, and pin 26/27 and board-side connections must be verified individually. The emulator's reset/fault models are not an electrical timing or SRAM safety certification.

### Side Quest 03B: mirroring, homebrew, DIP and audio

- Eight fresh mirroring tests support retaining the stock four-screen configuration for the eight classics. Horizontal mirroring corrected rendering issues in Dig Dug, Devil World and Micro Mages. A software override is not proof that one physical signal can reproduce the required nametable routing; investigate external SRAM and PPU addressing separately if these titles justify a reversible interface.
- 33 completed homebrew MAME runs: both tested Thwaite builds and Micro Mages were playable with the nominal watchdog. Micro Mages retains the rendering qualification above; mapper and other cartridge-hardware requirements must be independently checked before treating any homebrew as a stock-board programming candidate. LAN Master is excluded with the original watchdog intact.
- 2,048/2,048 live DIP checks (eight titles × 256 logical values), 104/104 settled warm-reset tests and 19 audio cases completed. Recommend one fixed logical DIP `0x00` for the eight NES classics, not an assumed physical switch orientation. Working audio was observed for all eight under the nominal watchdog. No bank-specific DIP selection is indicated.

### Minimum later-revision architecture and physical gates

| Function | Engineering decision for the eight classics |
| --- | --- |
| CPU and palette | RP2A03 with compatible 2C03-family RGB PPU; exact physical devices and side configuration remain to be sourced/verified |
| Program/graphics storage | Six 27C512 EPROMs, eight aligned 8 KiB banks per device; isolate and select A13/A14/A15 via reversible socket middleware |
| Controller interface | Passive P2 wiring for Select/Start, provisional numbered-board mapping above |
| Watchdog | Retain original, no override indicated by completed nominal-timeout testing |
| Nametable memory | Retain original four-screen arrangement |
| Mapper and DIP | No added mapper or bank-specific DIP circuitry indicated for the eight classics; fixed logical `0x00` |
| Bank switching | Power off first; verified shared reset interlock for later live selection |
| Active switching controller | Optional, only if required for safe sequencing, isolation or other measured needs |

A later populated side with the eight NES classics and the existing four-bank native VS side would represent a theoretical 12-game capacity, subject to compatible CPU/PPU population, power, control/video/audio routing and inter-CPU/reset behavior. This is not a physical dual-side operating result. An eight-bank original-side upgrade, or added mirroring/watchdog controls, remains optional future research rather than a P0 dependency.

The 24-page illustrated fidelity report, PDF, raw matrices, scripts and evidence archive are retained separately; all 40 non-native uploaded deliverables were independently downloaded and SHA-256 verified, and 3,993 internal evidence files checked. Overall status is PARTIAL PASS pending the endurance supplement and physical validation. No replacement NES-side EPROM programming, 2C03 PPU installation, physical P2 mapping, reset-circuit validation or cabinet startup has occurred. The priority remains validating the existing P1 power and A/V breakout, then installing and testing the already readback-verified P0 devices.

References: [Nintendo VS pinout](https://mikesarcade.com/cgi-bin/spies.cgi?action=url&page=VS_System.html&type=pinout); [NESdev controller serial order](https://www.nesdev.org/wiki/NES_controller); [schematic/harness ordering discrepancy](https://forums.nesdev.org/viewtopic.php?start=45&t=17213); [developer's VS porting notes](https://www.matthughson.com/2021/02/18/converting-an-nes-game-to-a-vs-system-game/); [NESdev VS hardware](https://www.nesdev.org/wiki/Vs._System); [watchdog circuit analysis](https://forums.nesdev.org/viewtopic.php?t=21337); [TI SN74LS123](https://www.ti.com/product/SN74LS123).

### Side Quest 03B endurance supplement

The eight original full-duration runs and eight short timing/audio top-ups completed. Each title accumulated 15:58.427 of active-controller testing and 10:06.505 of no-input operation (26:04.932 total per title), with the fixed logical DIP `0x00`, passive P2 input model, stock four-screen nametable behavior and nominal modeled 1,200 ms watchdog. Actual gameplay, restart and attract sequences were observed. The active-controller duration includes menus, pauses, deaths and other non-live-gameplay intervals; the evidence does not establish 15 minutes exclusively in live gameplay per title.

| Title | Maximum genuine `$4017` polling gap (ms), endurance supplement | Watchdog expirations |
| --- | ---: | ---: |
| Donkey Kong | 17.249 | 0 |
| Donkey Kong Jr. | 17.127 | 0 |
| Donkey Kong 3 | 83.408 | 0 |
| Mario Bros. | 66.739 | 0 |
| Popeye | 17.265 | 0 |
| Kung Fu | 25.822 | 0 |
| Dig Dug II | 135.860 | 0 |
| Lode Runner | 748.622 | 0 |

Across 752,400 emulated frames and 15,124,544 genuine `$4017` reads, no unexpected resets or crashes occurred. All eight produced measurable audio and returned to recognizable screens after intentional reset; no persistent rendering corruption was observed in captured gameplay. Lode Runner recorded 34 intervals exceeding 500 ms, none exceeding 750 ms, and retained 451.378 ms of observed margin against the nominal 1,200 ms watchdog threshold. The earlier 500 ms stress-test failure remains relevant; the endurance result does not justify shortening the watchdog interval.

**Status: PASS for modeled watchdog endurance, with a gameplay-duration qualification.** This supersedes the pending endurance status in the original 03B entry. The recommended hardware architecture remains unchanged: original RP2A03 and compatible 2C03-family PPU, six 27C512s, isolated A13/A14/A15 selection, passive P2 Start wiring, fixed logical DIP `0x00`, original watchdog and stock four-screen nametables. No additional game-dependent circuitry is indicated for the eight selected classics. Initial bank selection remains power-off; a verified shared reset interlock is required before live switching.

The nine-page illustrated supplement, per-title CSV and complete evidence archive are retained separately. All six new uploads matched Google Drive's independently returned SHA-256 checksums, and all 585 internal evidence files passed internal hash verification. Prior evidence, original ROMs and P0 remain unchanged.

This completes the planned emulation endurance investigation. Actual hardware timing, pinout, device compatibility, reset behavior, electrical tolerances and cabinet operation remain unverified. Resume the physical P0 breakout and staged validation rather than add hardware for unsupported edge cases.

## 2027-01-02: SQ04 / SQ04B NES survey closeout

The expanded NES survey and targeted endurance shakedown are complete. Across 267 distinct variants and 169 titles, 41 titles remain in the recommended emulation-only candidate pool (40 primary, one alternate), with Spelunker held in reserve after a narrow nominal watchdog pass and Spy vs. Spy excluded after five nominal expirations. Thwaite passed endurance and reduced watchdog diagnostics. See the [complete research record, preserved test tables and evidence hashes](side-quest-04-nes-compatibility.md) and [data-only candidate catalog and proposed pack selections](../../scripts/catalog/README.md).

The future menu-driven configuration/build engine is documented but deferred. No pack builds, physical NES tests or additional hardware requirements are authorized by these results. The physical P0 four-game programmed/readback-verified EPROM set remains unchanged; the next hands-on milestone is the reversible P1 harness/breakout construction, not the NES expansion.
