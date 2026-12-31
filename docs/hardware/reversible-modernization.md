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

The successful four-game reference creates a control group for deliberately testing edge cases in software before designing additional hardware. A separate experimental build is planned with `suprmrio` (bank 0), `vstetris` (bank 1), `btlecity` (bank 2) and `starlstr` (bank 3). These three additional games use the normal VS driver but support multiple PPUs through their game-specific DIP configuration. See [alternate PPU and missing-ROM research](vs-rom-ppu-compatibility.md#2026-12-30---extended-compatibility-research).

The test holds the emulated PPU fixed at RP2C04-0004, compares native-driver references with fixed-DIP and separately labeled bank-dependent DIP diagnostics, and investigates Tetris's two absent socket positions through independent 0x00/0xFF padding and CHR mirroring variants. Additional six-ROM mismatched-palette titles may be used to distinguish color errors from boot or gameplay failures. Mapper-dependent and DualSystem titles remain separate architectural research.

No extended experiment results are asserted yet. The preferred four-game alternate build is unchanged; no physical replacement EPROM programming or cabinet hardware validation has occurred.
