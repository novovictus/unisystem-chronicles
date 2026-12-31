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

| ZIP / set | Title/path | PPU relationship | DIP requirement | Expected result | Test priority |
| --- | --- | --- | --- | --- | --- |
| `iceclimb.zip` / `iceclimb` | VS. Ice Climber | Direct `RP2C04-0004` match | Use ordinary gameplay and coinage defaults. MAME records SW1:1-3 as coinage, SW1:4-5 as lives, SW1:6 as difficulty, SW1:7 as bear timer, and SW1:8 as unused. | Expected clean color path if ROM placement, EPROM type, and DIP settings are correct. | High, burn/test first |
| `excitebkj.zip` / `excitebkj` | VS. Excitebike, Japan variant | Direct `RP2C04-0004` family candidate | Use ordinary gameplay and coinage defaults. MAME records the DIP block as coinage, bonus bike, qualifying-time difficulty, and one unknown or unused bit. | Expected clean color path for the Japan variant. Do not generalize this to every Excitebike set. | High, burn/test first |
| `vstetris.zip` / `vstetris` | VS. Tetris | Compatibility-test candidate with `RP2C04-0004`, not a clean fixed-PPU match | MAME records PPU selection on SW1:6-8. Current interpretation for `RP2C04-0004` is SW1:6 ON, SW1:7 ON, SW1:8 OFF. Verify against the physical DIP-bank ON arrow. | External notes support multi-PPU behavior when DIP settings match the installed PPU. Validate actual color output on hardware. | Medium, after direct matches |
| `vsmahjng.zip` / `vsmahjng` | VS. Mahjong | Not a `RP2C04-0004` color match; MAME places it in the `RC2C03B` / `RP2C03B` group | Do not include in the first test pass. | Wrong colors are expected. Single-player mode, controller mapping, board behavior, and possible DualSystem assumptions remain unverified. | Low, reference only |

The active burn/test batch is `iceclimb`, `excitebkj`, and `vstetris`. `vsmahjng` remains a documented edge case rather than a current-cabinet recommendation.

## P0 multibank test batch, 2026-12-30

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

The MAME 0.276 driver documents three additional normal VS machine configurations with alternate PPU selection via DIP switches. Native PPU refers to the palette used by the stock driver, not the sole supported PPU.

| MAME set | Native PPU | ROM count | PPU DIP mask | Logical selection for RP2C04-0004 |
| --- | --- | --- | --- | --- |
| `vstetris` | RP2C04-0001 | 4 | `0xE0` | `0xC0` |
| `btlecity` | RP2C04-0001 | 6 | `0xC0` | `0xC0` |
| `starlstr` | 2C03 family | 6 | `0xE0` | `0xE0` |

These are logical values read by the games, not confirmed physical DIP ON/OFF orientations. The differently encoded PPU settings mean a shared static DIP state cannot be assumed. The proposed experiment compares baseline, fixed `0xC0` and fixed `0xE0` values, keeping other DIP bits documented, and compares game-specific settings only as a separate diagnostic. The PPU palette itself remains fixed during the shared-instance run. The goal is to identify whether ordinary static DIP settings can avoid additional switching circuitry.

Tetris uses 6C, 6B and 6A for PRG and 8B for CHR; 6D and 8A are absent in its native configuration. Its native driver exposes 8 KiB of CHR, whereas the six-ROM SMB driver exposes 16 KiB. In MAME, the normal CHR selection wraps to the available CHR region. The exploratory two-by-three factorial test will fill the absent 6D bank with 0x00 or 0xFF, and the absent 8A bank with 0x00, 0xFF or an exact mirror of 8B. This distinguishes padding effects from CHR mirroring without claiming that driven EPROM contents reproduce an electrically unpopulated socket.

Other possible experiments include normal six-ROM sets with a deliberately mismatched PPU (Stroke & Match Golf, Ladies Golf, Mach Rider, Soccer and Pinball), to distinguish wrong colors from functional incompatibility. Five-ROM, special-control, protection, mapper and dual-system configurations require separate treatment. All are pending experiments, not established compatibility results.
