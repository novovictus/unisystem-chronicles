# Side Quest 01 - VS. System Architectural Compatibility Survey

**2026-12-31 | Complete under emulation.** This is an independent exploratory study, not a P0 requirement or hardware compatibility certification. The preferred SMB / alternate Ice Climber / Excitebike Japan / Tetris (FF/FF) six-image build remains unchanged. The intent is to distinguish palette mismatch, PPU register behavior, special controls, ROM population and native mapper requirements.

## Method and scope

- Unmodified stock MAME 0.276 (Debian 13 x86-64, package 0.276+dfsg.1-1+deb13u1); 3,600 frames per case, 26 captured frames per run.
- Native driver and documented default DIP served as positive controls. The fixed motherboard experiment used the stock `suprmrio` RP2A03/RP2C04-0004 machine, 32 KiB PRG and 16 KiB CHR windows, whole logical DIP `0xD0` and standard physical-equivalent joystick/button inputs. No bank-dependent overrides.
- Lua projected the six 8 KiB ROM windows, verified every byte and requested soft reset. Native gameplay was then allowed to run without changes to game RAM, program ROM, protection values or PPU registers. Color mismatch is not a functional failure.
- Native daughterboard palette substitution replaced only the 192-byte palette member in a temporary archive with verified 0004 data. This preserves the native mapper, PPU device and default DIP, and produces an expected palette-checksum warning. It is not equivalent to replacing an RC2C05 device with a physical RP2C04.
- Passive traces sampled bank state once per frame and observed memory accesses. Mapper-window writes are write attempts, not proof that each changed bank state; intra-frame changes may be missed. No response to a protection read was supplied by tracing.
- Original archives and all six preferred P0 files remained byte-identical. No external ROMs, MAME source/binary changes, physical programming or cabinet tests.

Playability here means a recognizable credited game state, observed control-associated progress and continued operation during the bounded test. Not every control, course, level, death/continue, mode or multiplayer path was exercised. Light-gun cases were credited but received no synthetic trigger, aiming or hit events. Native defaults differ from fixed D0, so exact gameplay/timing and coinage need not match.

## Results summary

| Fixed motherboard result | Sets |
| --- | ---: |
| Correct palette and playable | 2 |
| Wrong palette but playable | 14 |
| Partial operation (light-gun input required) | 2 |
| Boot failure (RC2C05) | 2 |
| Additional mapper/special hardware required | 13 |
| **Total** | **33** |

33 distinct sets, 34 successful native ROM audits including host, 188 member identities verified, 91 completed MAME runs (83 baseline/diagnostic and eight CHR RAM trace repeats), 2,366 raw screenshots, 222 projection-slice readbacks, 182 DIP readbacks, 3,604 ordinary input transitions and 330 deliberately skipped gun-input events. All 41 supplied archive copies and six preferred P0 image hashes passed before/after comparison. Fourteen delivered evidence files were independently verified after retrieval.

## Standard motherboard ROM sets

All 15 ordinary six-ROM phase-1 sets entered recognizable, active gameplay in the fixed machine model. Slalom adds a functional sixteenth set with the tested five-ROM logical placement.

| MAME set | Native PPU | Fixed 0004 / D0 result | Observed |
| --- | --- | --- | --- |
| `vspinbal` | 0001 | Wrong colors, playable | Pinball score and ball count; magenta background, free play |
| `nvs_machridera` | 0001 | Wrong colors, playable | Course selection, race, position/score/energy; cyan road |
| `nvs_machrider` | 0002 | Wrong colors, playable | Round 1, moving road, position and timer; cyan road |
| `smgolf` | 0002 | Wrong colors, playable | Stroke play, shot-point and stroke counter; yellow/brown palette, free play |
| `smgolfb` | 0002 | Wrong colors, playable | Stroke play, shot position and count |
| `ladygolf` | 0002 | Wrong colors, playable | Course and shot progression |
| `ladygolfe` | 0002 | Wrong colors, playable | Alternate course, shot point and count |
| `vssoccer` | 0002 | Wrong colors, playable | Match, moving ball and players, clock; cyan turf |
| `vssoccera` | 0003 | Wrong colors, playable | Match, scrolling field, sprites and timer; nearly black turf |
| `excitebk` | 0003 | Wrong colors, playable | Challenge race, position/time/score; purple track |
| `excitebko` | 0003 | Wrong colors, playable | Active challenge race, rider and scrolling track |
| `vspinbalj` | 2C03 | Wrong colors, playable | Pinball board/score/balls; green background, free play |
| `smgolfj` | 2C03 | Wrong colors, playable | Course, shot count and distance; green/gray landscape |
| `suprmrioa` | 0004 | Correct colors, playable | Harder SMB revision, World 1-1 movement/jump/scroll |
| `skatekds` | 0004 | Correct colors, playable | Existing SMB graphics hack; movement/jump/scroll; title artifacts also native |
| `vsslalom` | 0002 | Wrong colors, playable | Qualifying run, speed, position and timer, with logical low CHR placement |
| `jajamaru` | RC2C05-01 | Boot failure | Solid lavender, initialization stall |
| `nvs_mightybj` | RC2C05-02 | Boot failure | Solid ochre, initialization status polling |
| `duckhunt` | 2C03 | Partial, gun required | Credits, aim/fire selection prompt; wrong colors |
| `hogalley` | 0001 | Partial, gun required | Credits, aim/fire selection prompt; wrong colors |

The pinball/golf free-play observations are title-specific interpretations of D0, not proof of universally shared free play.

### Slalom: logical CHR placement

Native Slalom has 32 KiB PRG and 8 KiB CHR. Its historical CHR chip label is 2A, but that label does not establish the native logical CHR offset in an expanded two-ROM model.

| Lower CHR | Upper CHR | Fixed 0004 / D0 |
| --- | --- | --- |
| Original 8 KiB | FF | Playable, wrong palette |
| Original 8 KiB | 00 | Playable, wrong palette |
| Original 8 KiB | Mirror of lower | Playable, wrong palette |
| Padded | Original 8 KiB | Unrecognizable graphical blocks |

All 26 sampled frames were pixel-identical across the three low-CHR placement variants. No native CHR select changes were observed. A separate `0x50` diagnostic cleared the bit-7 inverted-input setting and changed steering/speed behavior, not colors.

**Catalog caution:** the published ROM builder historically places Slalom's single CHR member in the 8A output, matching the package label. That literal high-half interpretation failed in the fixed SMB model. Logical native low placement corresponds to the first CHR window (8B in the shared model); this does not establish actual physical socket placement or board wiring. Keep Slalom experimental and do not use the current catalog mapping for physical programming without separate verification. The builder and the P0 programming candidate were not changed by this survey.

### RC2C05: device-level dependency

The RC2C05 family does more than permute colors: its PPU device swaps the behavior of registers `$2000` and `$2001` and identifies itself through status register bits.

| Case | Native status low-bit response | Fixed RP2C04-0004 result |
| --- | --- | --- |
| `jajamaru` | `0x1B` | Solid lavender; PC clustered at AD7A-AD82, controller writes stopped after one |
| `nvs_mightybj` | `0x3D` | Solid ochre; PC sampled at 8007/800A, approximately 15.3 million status reads, zero controller writes |

Mighty Bomb Jack FF, 00 and CHR-mirror variants all failed in the same state. Passive traces and source definitions support device-dependent initialization failure rather than a simple color discrepancy, without identifying a single isolated check as the sole cause or attempting to bypass protection.

## Daughterboard and special mapper characterization

All 13 native mapper/special hardware sets retained native operation when only the palette data was substituted. Native and palette-only trace counters matched. Light-gun cases reached credited menus, not confirmed gun gameplay. All 13 changed bank state before the first coin, establishing that dynamic mapping is not merely a later-game requirement.

Initial static projection was attempted for 11 cases by selecting the initial ordered 32 KiB PRG window and duplicating the initial 8 KiB CHR into both halves. Five produced partial or corrupt scenes, six failed to boot coherently, and none achieved coherent gameplay. Two CHR RAM cases were not projected. This tests a bounded initial mapping, not every possible static arrangement.

| Set | PRG / CHR ROM (KiB) | Native mapper / special requirement | Unique bank states precoin / total | CPU mapper-window writes | Protection reads (native) | Static result |
| --- | --- | --- | --- | ---: | ---: | --- |
| `drmario` | 64 / 32 | MMC1, PRG/CHR | 6 / 10 | 14,637 | 0 | Partial, malformed playfield |
| `goonies` | 64 / 64 | Konami VRC1 | 15 / 15 | 23,364 | 0 | Partial, title/menu fragments |
| `cstlevna` | 128 / 0 | UNROM, 16 KiB PRG banking and writable 8 KiB CHR RAM | 7 / 7 | 42,072 | 0 | Skipped, writable CHR RAM |
| `vsgradus` | 64 / 64 | Konami VRC1 | 15 / 15 | 18,576 | 0 | Partial, fragmented graphics/HUD |
| `nvs_platoon` | 128 / 128 | Sunsoft-3, 16 KiB PRG / 2 KiB CHR | 3 / 7 | 28,531 | 0 | Partial, scrambled graphics |
| `vsskykid` | 32 / 32 | Namco 108 | 3 / 3 | 57,568 | 0 | Partial, corrupt title/stage |
| `rbibb` | 64 / 32 | Namco 108 + RBI protection | 7 / 10 | 58,584 | 6 | Boot failure |
| `rbibba` | 64 / 32 | Namco 108 + RBI protection | 7 / 10 | 58,624 | 6 | Boot failure |
| `supxevs` | 128 / 32 | Namco 108 + Xevious protection | 8 / 10 | 480,490 | 8 | Boot failure |
| `tkoboxng` | 64 / 64 | Namco 108 + TKO protection | 83 / 130 | 74,748 | 8 | Boot failure |
| `topgun` | 128 / 0 | UNROM, writable 8 KiB CHR RAM, RC2C05-04 | 7 / 7 | 11,726 | 0 | Skipped, writable CHR RAM |
| `vsfdf` | 128 / 64 | Namco 108 + light gun | 6 / 9 | 128,298 | 0 | Boot failure |
| `vsgshoe` | 40 / 16 | Bankable 16 KiB EPROM, $4016 bit 2, CHR, RC2C05-03 and gun | 3 / 3 | 0 | 0 | Boot failure |

Initial native PRG windows were the last 32 KiB except Gumshoe, which starts with entries 1,2,3,4. Native CHR begins with 1 KiB entries 0-7 or writable RAM as applicable. The final count is unique observed state, not total transitions. TKO logged 515 transitions (first 500 saved in its capped detailed transition log).

A corrected read-only probe on the actual PPU videoram space captured 42,720 writes to pattern memory (`$0000-$1FFF`) for Castlevania and 25,744 for Top Gun. The source map installs writable 8 KiB CHR memory. No fictional ROM representation was generated for these cases. Reads of the common 2 KiB mirrored NVRAM at `$6000-$7FFF` do not independently establish extra daughterboard RAM.

## Engineering interpretation

- Ordinary RP2C04 and 2C03 palette mismatches often leave the game functional within tested paths. Palette correction is a distinct potential development path.
- RC2C05 register compatibility requires device behavior as well as palette mapping.
- Mapper support cannot be replaced merely by selecting a larger EPROM or an initial static image; initialization already exercises dynamic mapping. Some games also require writable CHR RAM, special protection or input devices.
- A future programmable mapper interface or universal PPU investigation is independent of P0. Nothing in the survey requires adding hardware to the preferred four-game prototype.

## Preservation and references

The 42-page illustrated report, raw traces, complete compatibility and mapper matrices, native audit data, manifests, screenshots, reproduction scripts and archive checks are retained privately. All 14 delivered evidence files were independently hash-verified. No ROM binaries or private evidence locations are included here.

- [MAME 0.276 VS driver](https://github.com/mamedev/mame/blob/mame0276/src/mame/nintendo/vsnes.cpp)
- [MAME 0.276 PPU implementation](https://github.com/mamedev/mame/blob/mame0276/src/devices/video/ppu2c0x.cpp)
- [MAME Lua memory system](https://docs.mamedev.org/luascript/ref-mem.html)
- [P0 final candidate and hardware limitations](reversible-modernization.md#2026-12-30---final-p0-tetris-candidate-and-emulation-validation)
- [Original PPU and completed DIP compatibility research](vs-rom-ppu-compatibility.md)

Software exploration is complete for the current session; the next main-project milestone is physical programming and independently verified readback of the existing Tetris build, not an intermediate Clu Clu Land hardware build.
