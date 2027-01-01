# Restoration Work Log

## 2027-01-01 - Side Quest 03B watchdog endurance supplement completed

All eight original endurance runs and eight timing/audio top-ups completed: each title accumulated 15:58.427 of active-controller testing and 10:06.505 of no-input operation. Across 752,400 frames and 15,124,544 genuine `$4017` reads there were zero nominal-timeout expirations, unexpected resets or crashes. All eight produced measurable audio, recovered recognizable screens after intentional reset and had no persistent rendering corruption in captured gameplay. Lode Runner's worst gap remained 748.622 ms (451.378 ms nominal margin); 34 gaps exceeded 500 ms and none exceeded 750 ms. PASS for modeled watchdog endurance, with the qualification that the active-controller interval is not exclusively live gameplay. The minimum hardware architecture is unchanged. All six supplemental uploads matched independently returned SHA-256 checksums and 585 archive evidence files passed internal verification. See [full endurance results](hardware/reversible-modernization.md#side-quest-03b-endurance-supplement). The prior pending status is retained below as history. P0 and original files remain unchanged; resume physical harness validation.

## 2027-01-01 - Side Quests 03 and 03B: NES conversion and hardware fidelity

A separate 2C03-family eight-bank emulation study validated the NES ROM layout and 48 conditional source slices. Donkey Kong, Donkey Kong Jr., Donkey Kong 3, Mario Bros., Popeye, Kung Fu, Dig Dug II and Lode Runner operated with a modeled Start interface; 56 directed transitions and 16 active return visits passed in the initial study. The subsequent hardware fidelity tests passed 274/274 modeled controller cases, including simultaneous two-player Mario Bros.; the motherboard schematic supports passive P2 Start contacts 9/11 and Select contacts 8/10, pending physical verification. No additional controller logic is indicated.

All eight played with working audio under the nominal modeled 1,200 ms watchdog in 19 completed gameplay/watchdog runs. Lode Runner produced the longest confirmed genuine polling gap (748.622 ms) and reset at 500 ms but passed the longer timeouts. No watchdog override, additional mapper, bank-specific DIP logic or mirroring hardware is indicated for the eight classics. The preferred logical DIP is `0x00`; retain four-screen nametable behavior. LAN Master did not service the modeled watchdog; horizontal mirroring corrected rendering issues in Dig Dug, Devil World and Micro Mages. All 56 directed transitions and 1,644 ROM readbacks passed in the fidelity switching study, but uncontrolled live switching caused crashes and persistent SRAM changes. Power-off bank selection is the initial physical policy; a later live selector requires verified shared reset sequencing and stable address lines before release.

Overall PARTIAL PASS, with the eight longer endurance runs (15 minutes active plus 10 minutes idle per title) still pending. Shorter exact-watchdog tests captured 210-230 emulated seconds per title with zero nominal-timeout expirations. The full report and evidence remain separate; all 40 non-native fidelity deliverables were independently downloaded and hash-verified. See [detailed Side Quests 03/03B findings](hardware/reversible-modernization.md#2027-01-01---side-quests-03-and-03b-nes-conversion-and-hardware-fidelity). No physical NES-side programming or cabinet operation has occurred; P0 and all previous evidence are unchanged.

## 2027-01-01 - Side Quests 02 and 02B: 27C512 eight-bank feasibility

The separate RP2C04-0002 emulation study passed six 64 KiB image builds, all 48 bank slices, all 56 directed bank transitions and all 12 expected A15 fault aliases with eight games. Side Quest 02 used Tetris as the explicit alternate while the corrected From Below archive was unavailable; seven titles had correct colors at `0x60/0x64`, and Tetris remained playable with the wrong palette. Slalom completed its qualifying course with 1.74 seconds remaining using ordinary joystick controls. Side Quest 02B verified the developer-supplied From Below beta 0.10.0, replaced only bank 7 and preserved all 42 earlier bank slices. Eight titles ran with correct palettes at one fixed logical DIP `0x64`, but From Below was demonstrably silent at every common setting `0x64-0x67`; `0x04` enabled both music and effects outside the common palette intersection. Extended play cleared 40 lines and scored 7120; game-over and restart passed. The 27C512 capacity and logical bank-selection concept is a PASS, overall compatibility remains partial, and no physical hardware has been tested. See [detailed Side Quests 02/02B findings and hardware implications](hardware/reversible-modernization.md#2027-01-01---side-quests-02-and-02b-27c512-eight-bank-feasibility). P0 and its programmed 27C256 images are unchanged.


## 2026-12-31 - P0 physical EPROM programming and readback PASS

All six replacement 27C256-family EPROMs (6A, 6B, 6C, 6D, 8A, 8B) were programmed with the validated preferred SMB / alternate Ice Climber / Excitebike Japan / Tetris FF/FF images on the Windows 7 GQ-4X bench. Each was independently dumped and all six 32768-byte readbacks matched the expected SHA-256 hashes, covering all 24 game-bank slices (192 KiB total). The apparent first-chip discrepancy was CertUtil's spaced hexadecimal output, not a hash mismatch. No Clu Clu Land intermediate burn was performed. See [physical programming record](hardware/eprom-programming-notes.md#2026-12-31---p0-replacement-eprom-programming-and-physical-readback).

The next task is the removable P1 power and A/V harness/breakout to bypass the original power supply and CRT. Socket middleware and cabinet startup follow validation of the breakout, power and video environment. No replacement EPROM installation, electrical validation or cabinet boot has occurred.

## 2026-12-31 - Side Quest 01 completed; physical P0 candidate selected

An independent architectural compatibility survey evaluated 33 additional VS sets with stock MAME 0.276: 91 completed runs, 34 native audits and 2,366 emulator screenshots. Sixteen sets were playable within the bounded test, two light-gun titles reached selection prompts, two RC2C05 sets failed initialization and thirteen additional mapper/special hardware sets exhibited dynamic bank changes before the first coin. Slalom's logical low CHR placement worked with FF, zero and mirror upper fills; literal high-half placement corrupted graphics. Full results, limitations and preservation details are in [Side Quest 01](hardware/side-quest-01-architectural-compatibility.md).

The software testing session is complete. The Clu Clu Land reference is retained but will not be burned as an intermediate hardware test. Proceed directly to programming the existing preferred six-image SMB / alternate Ice Climber / Excitebike Japan / Tetris FF/FF build, followed by independent physical dumps and hash verification. SMB bank 0 is the initial runtime control. Physical programming, electrical checks and cabinet operation remain pending. See [P0 hardware-stage decision](hardware/reversible-modernization.md#2026-12-31---p0-hardware-stage-decision).

## 2026-12-30 - Final P0 Tetris candidate and complete palette validation

The extended compatibility experiments and final four-game MAME validation passed the intended P0 architecture using a fixed RP2C04-0004, logical DIP `0xD0`, two common bank bits and standard controls. The new preferred bank order is `suprmrio`, `iceclimba`, `excitebkj`, `vstetris` (FF-filled 6D and 8A bank-3 slices). All six Tetris population variants passed the controlled tests; the original builder's FF/FF output was selected. All 18 bank-0 through bank-2 slices remain identical to the earlier preferred reference, and all 24 slices and six full image hashes passed independent verification.

The extended active tests demonstrated Mario's run-speed difference, Ice Climber's hammer animation and block break, Excitebike Challenge 1 completed in 50.46 seconds, and Tetris progression to 58 lines, level 6, score 11,006 using ordinary input. The seven-game/eight-DIP sweep yielded 56/56 playable cases, 36 with correct palettes. Across the final run: 82 completed MAME cases, 786 successful emulated slice readbacks, 3,141 screenshots and a 31-page illustrated report. All evidence and programming files were retained separately. Remaining inconclusive control details and electrical risks are recorded in the [final P0 results](hardware/reversible-modernization.md#2026-12-30---final-p0-tetris-candidate-and-emulation-validation); the [full palette matrix and DIP mapping](hardware/vs-rom-ppu-compatibility.md#2026-12-30---completed-fixed-ppu-palette-matrix) are documented separately. The earlier builds and original dumps are unchanged. No actual chip programming, cabinet startup or adapter validation has occurred.

## 2026-12-30 - Emulated P0 bank selection and alternate Ice Climber

The first reference build booted all four games under matched MAME drivers, but the shared SMB instance produced a blank Ice Climber B-1 display despite correct ROM region readbacks. A focused input-bit diagnostic restored the display. Rather than add control circuitry, a separate build with `iceclimba` was generated and independently validated; only four bank-1 PRG slices changed, with both CHR images unchanged.

The alternate build passed the logical engineering objective under stock MAME 0.276: all four games booted in both bank-switch directions at 600 and 1800 frames, entered active gameplay using ordinary controls and remained playable after switching away and back. 306 emulated slice readbacks passed across 23 cases; 540 screenshots and 924 input transitions were captured. Some individual control effects remain inconclusive, so the exhaustive test is a partial pass. No cabinet power-up, physical programming or hardware verification was performed.

At this milestone the alternate build became the preferred P0 reference candidate. A separate extended compatibility study was started for Tetris, Battle City and Star Luster (DIP palette selection and Tetris missing-ROM padding/mirroring), without changing the preferred build. See [emulation results and next experiments](hardware/reversible-modernization.md#2026-12-30---mame-logical-bank-selection-validation).

## 2026-12-30 - P0 multibank ROM image software validation

A reproducible four-game reference build was generated for the installed RP2C04-0004 PPU and SUB-side six-socket layout. The bank order is the verified original VS. Super Mario Bros. dump, VS. Ice Climber, VS. Excitebike (Japan) and VS. Clu Clu Land. Tetris is deferred until after the six-ROM hardware configuration has been validated.

The software smoke tests passed without script changes. Six 32768-byte images and all 24 individual bank slices were independently verified against the source ROMs; simulated full-device readback passed, and an intentional corruption was correctly detected at the affected socket and bank. Reference images and hash manifests have been retained.

See [P0 image generation and software validation](hardware/reversible-modernization.md#2026-12-30---p0-multibank-image-generation-and-software-smoke-test). Physical programming, readback and hardware tests remain pending.

## 2026-12-28 - Reversible modernization and native ROM-socket bank-selection concept

The restoration scope has expanded to investigation of a removable, no-cut external cabinet interface for ATX power, LCD video conversion, audio, diagnostics and control routing using commonly available components. The initial prototype is intended to use an edge-connector harness, accessible terminals and a removable mounting panel. A right-angle cage-mounted integrated PCB is a possible later revision.

The December 24 EPROM substitution work led to a separate idea: instead of repeating the same 8 KiB image four times in each 27C256, use the additional A13/A14 address inputs to select aligned banks independently of the original motherboard address decoding. Six replacement EPROMs per side and a common selector connected through removable socket adapters could provide four game configurations per side, potentially eight with a suitably populated second side and side selection.

Candidate parts have been acquired or ordered for bench prototyping. The detailed [initial concept, preservation requirements, prior art and validation sequence](hardware/reversible-modernization.md) are recorded now, before circuit implementation or community outreach. This is a planning milestone; replacement EPROM programming, cabinet power-up and modernization/bank-selection tests remain pending.

A further independently conceived refinement is [socket middleware](hardware/reversible-modernization.md#socket-middleware-stacked-socket-pin-isolation-2026-12-28): two stacked sacrificial DIP sockets with selected motherboard-facing pins isolated and intercepted at the middle interface. A detachable harness would connect those taps to the bank selector without permanent motherboard or cage alterations. The construction is proposed, not yet physically tested.

## 2026-12-24 - Original EPROM preservation and programmer diagnostics

All six installed MDS-SM4 EPROMs were successfully dumped on the Windows 7/GQ-4X bench setup. Intermittent stuck-high data bits and all-FF reads initially affected the Intel devices, even when repeated reads were identical. A known-good 1C reread exposed the intermittent read-path problem. After socket cleaning, USB cable-end cleaning/reconnection and a laptop reboot, the affected reads were recovered and verified. The two Mitsubishi devices passed on their first attempts.

All six accepted 8 KiB images have matching repeated reads and match the documented MAME Set E Rev 4 CRC32 and SHA-1 values (48 KiB total). The clean backup was separated from the complete diagnostic archive; SHA-256 hashes were rechecked after cleanup and renaming. See [ROM preservation results and hash manifest](hardware/vs-super-mario-bros-rom-preservation.md#2026-12-24---original-eprom-dump-and-verification) for the failure sequence and final manifest. No replacement programming or runtime test is recorded at this stage.

## 2026-06-10 - Marquee lighting inspection and retrofit

Worked through the marquee lighting assembly after noticing an unexplained dangling plug and tracing it into the top of the cabinet.

Observed condition:

- Found a sticker with prior coin-operator details, but the text was not readable.
- Disassembled the original fluorescent light fixture for inspection.
- The fixture appears to be Japanese-origin hardware.
- The tube is Mitsubishi-branded and not a normal U.S. replacement size.
- The original assembly had no fluorescent starter/ignitor present.
- The original assembly used a single transformer.
- Original cabling was retained and tied up rather than cut out.

Work performed:

- Bracketed modern mini fluorescent fixtures into the marquee area.
- Left the original Japanese fixture and cabling documented in place as part of the cabinet history.
- Restored marquee illumination while avoiding destructive removal of original lighting parts.

Notes:

- The original lighting hardware should be treated as cabinet provenance even though it is no longer the active illumination source.
- The unreadable coin-operator sticker is worth photographing again under better lighting before further cleaning.

## 2026-06-10 - Locks, coin door, and back door

Worked through the cabinet locks and access hardware.

- Picked the existing coin door lock.
- Replaced the coin lock with a known-key lock.
- Bagged the original coin lock and left it in the coin bucket for provenance.
- Found a drilled quarter slug dated 1974 jammed in the coin mechanism.
- Preserved the 1974 drilled quarter as an internal cabinet easter egg by stringing it with chicken wire and placing it in the coin box.
- Removed drywall screws that had been used to secure the back door.
- Found the old back-door lock bracket.
- Made a fiberboard reinforcement for the bracket.
- Installed a rear lock keyed the same as the front coin door lock.

Notes:

- The lock work improves serviceability while retaining removed original parts with the cabinet.
- The drilled 1974 quarter is preserved as found-object provenance rather than discarded as debris.

## 2026-06-08 - Documentation preservation handoff

On acquisition day, before the restoration work had progressed very far, the large manuals and physically oversized schematics were handed off for professional scanning.

The scanning was arranged through The UPS Store but later declined. These are the kinds of Nintendo service materials that many operators and collectors never see in person.

Scope:

- Large-format schematics.
- Oversized manual pages.
- Nintendo VS. UniSystem / cabinet-related service documentation.
- Material intended for high-resolution archival scanning and later preservation indexing.

## 2026-06-08 - Initial acquisition

Cabinet has been acquired and photographed after unloading and opening.

Initial known condition:

- Cabinet is an orange Nintendo cabinet, described as a Donkey Kong Jr. cabinet.
- It has been converted to Nintendo VS. UniSystem hardware.
- It reportedly had VS. Golf installed at some point.
- It currently has a VS. Super Mario Bros. ROM kit installed.
- PPU observed/reported: `RP2C04-0004`.
- Known issue: bad speaker hum.
- Monitor reported solid.
