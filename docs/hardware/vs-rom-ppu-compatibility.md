# VS. UniSystem ROM and PPU Compatibility Notes

The current working configuration is:

- Cabinet: original orange Nintendo cabinet, likely Donkey Kong Jr. origin.
- Current platform: Nintendo VS. UniSystem conversion.
- Current game state: VS. Super Mario Bros. ROM kit installed.
- Current PPU: `RP2C04-0004`.

The edge connector and harness show evidence of prior conversion work, including cut or missing wires. That condition should be documented as part of the cabinet's conversion history. It is not currently being treated as a reason to pursue DualSystem restoration.

## PPU notes

`RP2A03` / `2A03` is the Ricoh CPU/APU used in NTSC NES-derived hardware. It contains the 6502-derived CPU core and audio functionality. Video output is handled by a separate PPU.

For Nintendo VS. System hardware, the PPU is typically a separate 40-pin Ricoh chip marked with names such as:

- `RP2C04-0001`
- `RP2C04-0002`
- `RP2C04-0003`
- `RP2C04-0004`
- `RP2C03B`
- `RP2C05-xx`

## Current EPROM test batch, 2026-06-10

Historical pre-emulation assessment. The switch interpretation and candidate priority below are preserved as recorded at the time, not current hardware instructions; see the completed palette matrix and preferred configuration at the end of this document.

| ZIP / set | Title/path | PPU relationship | DIP requirement | Expected result | Test priority |
| --- | --- | --- | --- | --- | --- |
| `iceclimb.zip` / `iceclimb` | VS. Ice Climber | Direct `RP2C04-0004` match | Use ordinary gameplay and coinage defaults. MAME records SW1:1-3 as coinage, SW1:4-5 as lives, SW1:6 as difficulty, SW1:7 as bear timer, and SW1:8 as unused. | Expected clean color path if ROM placement, EPROM type, and DIP settings are correct. | High, burn/test first |
| `excitebkj.zip` / `excitebkj` | VS. Excitebike, Japan variant | Direct `RP2C04-0004` family candidate | Use ordinary gameplay and coinage defaults. MAME records the DIP block as coinage, bonus bike, qualifying-time difficulty, and one unknown or unused bit. | Expected clean color path for the Japan variant. Do not generalize this to every Excitebike set. | High, burn/test first |
| `vstetris.zip` / `vstetris` | VS. Tetris | Compatibility-test candidate with `RP2C04-0004`, not a clean fixed-PPU match | MAME records PPU selection on SW1:6-8. Current interpretation for `RP2C04-0004` is SW1:6 ON, SW1:7 ON, SW1:8 OFF. Verify against the physical DIP-bank ON arrow. | External notes support multi-PPU behavior when DIP settings match the installed PPU. Validate actual color output on hardware. | Medium, after direct matches |
| `vsmahjng.zip` / `vsmahjng` | VS. Mahjong | Not a `RP2C04-0004` color match; MAME places it in the `RC2C03B` / `RP2C03B` group | Do not include in the first test pass. | Wrong colors are expected. Single-player mode, controller mapping, board behavior, and possible DualSystem assumptions remain unverified. | Low, reference only |

The active burn/test batch is `iceclimb`, `excitebkj`, and `vstetris`. `vsmahjng` remains a documented edge case rather than a current-cabinet recommendation.

## P0 multibank test batch, 2026-12-30

Historical first reference build; superseded by the subsequent alternate Ice Climber and Tetris results below.

The current P0 reference build supersedes the June 10 burn/test batch for the first bank-selection experiment. It uses `suprmrio`, `iceclimb`, `excitebkj` and `cluclu`, all native six-ROM sets for `RP2C04-0004`. `vstetris` remains a later four-ROM compatibility test rather than an active P0 selection. The software build passed; physical compatibility and title-specific DIP settings still require validation. See the [P0 software smoke-test results](reversible-modernization.md#2026-12-30---p0-multibank-image-generation-and-software-smoke-test).

## Platform caveats from external references

- A UniSystem is expected to run one game path at a time.
- Games using 8 or 12 ROMs should be treated as possible DualSystem-only candidates until verified otherwise.
- `RP2C04` PPUs can be physically and functionally interchangeable in some cases, but palette output changes and may be wrong.
- The VS RGB PPU family matters. `2C03`, `2C04`, and `2C05` paths are not interchangeable assumptions.
- Some titles, especially Tetris and Duck Hunt, have looser PPU behavior than a simple one-title/one-PPU rule suggests, so exact board photos, chip markings, DIP settings, and output validation matter.

## 2026-12-30 - Ice Climber revision finding

The original reference build used `iceclimb` (IC4-4 B-1). Although the PPU and six-ROM layout match the cabinet, the [MAME 0.276 VS driver](https://github.com/mamedev/mame/blob/mame0276/src/mame/nintendo/vsnes.cpp) models an additional active-low input on mask `0x08` for each controller port in this revision. It failed to display a recognizable scene in an otherwise successful shared-instance ROM-only cycle until those bits were asserted in a separate diagnostic. The alternate `iceclimba` (IC4-4 ?) revision booted and entered gameplay in the same fixed SMB machine model without special input assertions. It is now the preferred P0 selection. See [logical bank-selection validation](reversible-modernization.md#2026-12-30---mame-logical-bank-selection-validation). Historical test-batch entries above are retained as research history.

## 2026-12-30 - Extended compatibility research

Historical test plan; the completed seven-game palette sweep and Tetris population results are documented below and in the modernization notes.

The MAME 0.276 driver documents three additional normal VS machine configurations with alternate PPU selection via DIP switches. Native PPU refers to the palette used by the stock driver, not the sole supported PPU.

| MAME set | Native PPU | ROM count | PPU DIP mask | Logical selection for RP2C04-0004 |
| --- | --- | --- | --- | --- |
| `vstetris` | RP2C04-0001 | 4 | `0xE0` | `0xC0` |
| `btlecity` | RP2C04-0001 | 6 | `0xC0` | `0xC0` |
| `starlstr` | 2C03 family | 6 | `0xE0` | `0xE0` |

These are logical values read by the games, not confirmed physical DIP ON/OFF orientations. The differently encoded PPU settings mean a shared static DIP state cannot be assumed. The proposed experiment compares baseline, fixed `0xC0` and fixed `0xE0` values, keeping other DIP bits documented, and compares game-specific settings only as a separate diagnostic. The PPU palette itself remains fixed during the shared-instance run. The goal is to identify whether ordinary static DIP settings can avoid additional switching circuitry.

Tetris uses 6C, 6B and 6A for PRG and 8B for CHR; 6D and 8A are absent in its native configuration. Its native driver exposes 8 KiB of CHR, whereas the six-ROM SMB driver exposes 16 KiB. In MAME, the normal CHR selection wraps to the available CHR region. The exploratory two-by-three factorial test will fill the absent 6D bank with 0x00 or 0xFF, and the absent 8A bank with 0x00, 0xFF or an exact mirror of 8B. This distinguishes padding effects from CHR mirroring without claiming that driven EPROM contents reproduce an electrically unpopulated socket.

Other possible experiments include normal six-ROM sets with a deliberately mismatched PPU (Stroke & Match Golf, Ladies Golf, Mach Rider, Soccer and Pinball), to distinguish wrong colors from functional incompatibility. Five-ROM, special-control, protection, mapper and dual-system configurations require separate treatment. All are pending experiments, not established compatibility results.

## 2026-12-30 - Completed fixed PPU palette matrix

MAME 0.276 emulation held the PPU fixed at RP2C04-0004 and lower five DIP bits at `0x10`. All eight permutations of mask `0xE0` were tested for seven titles, using independently audited native-driver references. Each case included title/attract capture and active gameplay after reset. Correct color required the native-reference title RGB hash to match, with visual review of title, attract and gameplay imagery.

| Title / MAME set | 0x10 | 0x30 | 0x50 | 0x70 | 0x90 | 0xB0 | 0xD0 | 0xF0 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| VS. Super Mario Bros. (`suprmrio`) | Correct | Correct | Correct | Correct | Correct | Correct | Correct | Correct |
| VS. Ice Climber alternate (`iceclimba`) | Correct | Correct | Correct | Correct | Correct | Correct | Correct | Correct |
| VS. Excitebike Japan (`excitebkj`) | Correct | Correct | Correct | Correct | Correct | Correct | Correct | Correct |
| VS. Tetris (`vstetris`) | Wrong | Wrong | Wrong | Wrong | Wrong | Wrong | Correct | Wrong |
| VS. Battle City (`btlecity`) | Wrong | Wrong | Wrong | Wrong | Wrong | Wrong | Correct | Correct |
| VS. Star Luster (`starlstr`) | Wrong | Wrong | Wrong | Wrong | Wrong | Wrong | Wrong | Correct |
| VS. Clu Clu Land (`cluclu`) | Correct | Correct | Correct | Correct | Correct | Correct | Correct | Correct |

All 56 cases booted and entered attract mode and gameplay. 36 had correct palettes; 20 displayed wrong colors but remained functional. No graphics corruption or unexpected boot failure was observed. This demonstrates compatibility for the tested execution paths, not all game controls or hardware behavior (Star Luster firing remained inconclusive).

### PPU selector reference

These are the documented logical **selector field** values, not whole DIP bytes or physical switch positions. The lower gameplay bits are kept separate. The results above reflect a fixed 0004 PPU, not an empirical sweep of every physical PPU type.

| PPU | Tetris (mask 0xE0) | Battle City (mask 0xC0) | Star Luster (mask 0xE0) |
| --- | --- | --- | --- |
| RP2C04-0001 | `0x00` | `0x00` | `0x20` |
| RP2C04-0002 | `0x40` | `0x40` | `0x60` |
| RP2C04-0003 | `0x80` | `0x80` | `0xA0` |
| RP2C04-0004 | `0xC0` | `0xC0` | `0xE0` |
| 2C03 family | `0x20` | Not documented | `0x00` |

Source: [MAME 0.276 VS driver](https://github.com/mamedev/mame/blob/mame0276/src/mame/nintendo/vsnes.cpp). Additional commented, not officially selectable, 2C03-like values were tested: Tetris selector `0x60/0xA0/0xE0` and Star Luster selector `0x40/0x80/0xC0`. Tetris whole-byte `0x30/0x70/0xB0/0xF0` produced identical wrong-color title RGB hashes on fixed 0004; Star Luster `0x10/0x50/0x90/0xD0` likewise produced identical wrong-color title RGB hashes. Battle City ignores bit 5 for palette selection (documented as unknown); adjacent pairs produced identical title RGB in the sweep. These observations distinguish measured duplicates from documented PPU menu options.

### Preferred common DIP for P0

`0xD0` is the only tested whole-byte setting with correct palettes for the desired SMB, alternate Ice Climber, Japan Excitebike and Tetris combination. Battle City also has correct colors at that setting; Star Luster would require a different upper selector for authentic colors. No bank-dependent DIP circuitry is needed for the four preferred games in the emulated configuration.

| Game | Gameplay settings at logical `0xD0` | Differences from `0x10` / `0xF0` |
| --- | --- | --- |
| SMB | 1 coin/credit; 3 lives; bonus at 200 coins; fast timer; 3 continue lives | `0x10`: slow timer, 4 continue lives; `0xF0`: bonus at 250 coins |
| Ice Climber alternate | 1 coin/credit; 4 lives; easy; short bear timer; unused bit 7 set | `0x10`: long bear timer, unused bit clear; `0xF0`: hard |
| Excitebike Japan | 1 coin/credit; bonus every 100k; first-half easy, second-half hard; unknown bit 7 set | `0x10`: both easy; `0xF0`: both hard |
| Tetris | Easy; unknown bit 4 set; bits 0/1 clear; PPU selector `0xC0` | `0x10`: selects 0001; `0xF0`: undocumented 2C03-like wrong colors |

Ordinary coin/start worked for all four; no free-play selection is present at this common setting. Tetris has no documented coinage selector. A common logical DIP does not imply equivalent gameplay settings across games.

**Physical DIP caution:** `0xD0 = 11010000b`. MAME's inverted location syntax (`SW1:!n`) models active-high switches, as explained by [MAME 0.276 ioport.cpp](https://github.com/mamedev/mame/blob/mame0276/src/emu/ioport.cpp). Under that model, 5, 7 and 8 would be ON, with 1, 2, 3, 4 and 6 OFF. The actual SUB-side DIP identification, numbering, polarity and orientation have not been verified, so these are not confirmed cabinet switch positions. This supersedes the tentative June switch interpretation above.

See [final P0 candidate and emulation validation](reversible-modernization.md#2026-12-30---final-p0-tetris-candidate-and-emulation-validation) for the Tetris FF/FF population decision, full image hashes, bank-selection tests, detailed controls and physical limitations. The complete illustrated report, original evidence and machine-readable results are retained separately.

## 2026-12-31 - Side Quest 01 architectural compatibility survey

The independent [Side Quest 01 results](side-quest-01-architectural-compatibility.md) cover 33 additional game sets tested in stock MAME with the fixed RP2C04-0004 motherboard model and native controls. Sixteen were playable in the bounded test (two correct palette, fourteen wrong palette), two reached light-gun selection prompts, two RC2C05 sets failed initialization, and thirteen native mapper/special hardware sets could not be made coherently playable through the fixed-ROM projection methodology. The detailed results separate logical CHR population, palette differences, PPU register behavior and mapper or writable-CHR dependencies. They do not widen the verified physical P0 scope.

## 2027-01-01 - RP2C04-0002 eight-bank DIP intersection

Side Quests 02 and 02B tested the same seven native VS sets in a fixed `smgolf` RP2C04-0002 emulated host, with Tetris or From Below VS beta 0.10.0 as the eighth bank. Battle City and Star Luster have correct colors together at `0x60/0x64`; Tetris requires `0x40/0x44` for correct colors, which breaks Star Luster's palette. From Below instead supplies a common all-eight correct-palette intersection exactly at `0x64-0x67`, but all four settings measurably silence both its music and effects. Its correct-palette, fully enabled audio setting `0x04` does not satisfy the other seven-game lineup. These are logical DIP bytes, not verified physical switch positions.

See the [complete eight-bank results, source integrity and DIP field masks](reversible-modernization.md#2027-01-01---side-quests-02-and-02b-27c512-eight-bank-feasibility). The installed RP2C04-0004 P0 remains unchanged. No physical 0002 configuration has been tested.

## 2027-01-01 - 2C03-family NES conversion compatibility

Side Quests 03 and 03B investigated a separate eight-bank NES conversion using the six-ROM VS motherboard layout, original RP2A03, a fixed 2C03-family RGB palette, logical DIP `0x00` and modeled NES Start/Select inputs. The four RP2C04 variants produced incorrect NES colors. The eight classics below were playable with ordinary modeled controls and working audio under the nominal 1,200 ms watchdog; the subsequent endurance supplement passed for all eight titles, subject to the active-controller duration qualification below.

| Title | Preferred nametable behavior | Initial watchdog result at 1,200 ms |
| --- | --- | --- |
| Donkey Kong | Stock four-screen | Pass, bounded run |
| Donkey Kong Jr. | Stock four-screen | Pass, bounded run |
| Donkey Kong 3 | Stock four-screen | Pass, bounded run |
| Mario Bros. | Stock four-screen | Pass, simultaneous two-player demonstrated |
| Popeye | Stock four-screen | Pass, bounded run |
| Kung Fu | Stock four-screen | Pass, bounded run |
| Dig Dug II | Stock four-screen | Pass, bounded run |
| Lode Runner | Stock four-screen | Pass, longest observed polling gap 748.622 ms |

Dig Dug and Devil World are additional candidates with horizontal-mirroring dependencies; retain stock four-screen for the eight preferred classics. Both Thwaite builds and Micro Mages played at the nominal watchdog timeout, but Micro Mages rendering benefited from horizontal mirroring and the homebrew mapper/hardware requirements remain separate from a stock-board claim. LAN Master did not service the modeled watchdog and is excluded from the intact-watchdog lineup. Japanese Devil World revisions behaved identically in the tested conditions; the European revision introduces PAL timing differences.

See [Side Quests 03/03B hardware fidelity results](reversible-modernization.md#2027-01-01---side-quests-03-and-03b-nes-conversion-and-hardware-fidelity) for the P2 mapping, watchdog polling gaps, reset sequence, evidence and physical requirements. These are conditional emulation results, not a replacement for the installed RP2C04-0004 P0 configuration or a recommendation to change its logical DIP `0xD0`.

The [03B endurance supplement](reversible-modernization.md#side-quest-03b-endurance-supplement) subsequently completed with zero watchdog expirations, crashes or unexpected resets across all eight titles; every title produced measurable audio. Each accumulated 15:58.427 of active-controller testing and 10:06.505 of no-input operation. This does not establish 15 minutes exclusively in live gameplay. Lode Runner retained the worst-case observed polling gap of 748.622 ms, leaving 451.378 ms of nominal watchdog margin. No changes to the preferred shared hardware or logical DIP `0x00` are indicated; physical validation remains pending.
