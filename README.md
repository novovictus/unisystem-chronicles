# UniSystem Chronicles

Documentation of an original orange Nintendo cabinet converted from Donkey Kong Jr. to VS. UniSystem operation.

The repository records the cabinet as found, conversion evidence, hardware state, restoration work, ROM and PPU relationships, and preservation material produced during the project.

## Cabinet state

```text
Original Donkey Kong Jr. orange Nintendo cabinet
-> converted to Nintendo VS. UniSystem
-> previously ran VS. Golf / Stroke & Match Golf
-> currently fitted with a VS. Super Mario Bros. MDS-SM4 ROM kit
```

Current board configuration:

```text
Board: Nintendo MDS-01-CPU
PPU:   RP2C04-0004
Game:  VS. Super Mario Bros.
```

The installed ROM kit was supplied in a Nintendo of America envelope shipped in January 2000. That date reflects service-stock or replacement-kit provenance, not the original game release.

## Preservation approach

The original EPROMs will be removed, read repeatedly, and verified before any runtime testing. Verified copies will be written to replacement EPROMs so the originals can be preserved and stored.

The `RP2C04-0004` PPU will remain installed. No reliable expendable drop-in replacement has been identified, and removing it would add mechanical risk without a preservation benefit.

**2026-12-24 preservation status:** All six original EPROMs have been dumped, verified by repeated matching reads, and cross-checked against the documented MAME Set E Rev 4 hashes. The clean backup and full diagnostic archive are retained separately. See [ROM preservation results](docs/hardware/vs-super-mario-bros-rom-preservation.md#2026-12-24---original-eprom-dump-and-verification). Replacement-EPROM programming and cabinet runtime testing remain pending.

## Documentation

- [VS. Super Mario Bros. ROM Preservation](docs/hardware/vs-super-mario-bros-rom-preservation.md)
- [VS. UniSystem ROM and PPU Compatibility Notes](docs/hardware/vs-rom-ppu-compatibility.md)
- [EPROM Programming Notes](docs/hardware/eprom-programming-notes.md)
- [Restoration Work Log](docs/work-log.md)
- [Reversible VS. UniSystem Modernization](docs/hardware/reversible-modernization.md)
- [ROM Builder and MAME Validation Tools](scripts/README.md)

## Project goals

- Document the cabinet's physical state and conversion history.
- Record repair, validation, and restoration work.
- Preserve original EPROM contents and hardware provenance.
- Produce high-resolution scans and photo documentation where useful.
- Publish technical observations that may help other Nintendo VS. System restorations.

## Reversible modernization, 2026-12-28

Following the original EPROM preservation work, I am exploring a self-funded, open engineering project to modernize the cabinet's power, display, audio and diagnostic interfaces without cutting its existing wiring or altering the original Nintendo hardware. A secondary research objective is selectable game banks using the extra address lines on individual 27C256 replacement EPROMs in the original motherboard sockets, potentially supporting four games per side and eight across both halves of the board.

The modernization and bank-selection hardware architecture remains proposed, not yet validated. See the [initial design intent and development plan](docs/hardware/reversible-modernization.md). Community collaboration and reproducible documentation are the goals, rather than a competing commercial multigame product.

**2026-12-30 P0 progress:** The first four-game, six-EPROM reference build passed software smoke tests, including independent verification of all 24 bank slices and simulated readback corruption detection. See [P0 image generation and software validation](docs/hardware/reversible-modernization.md#2026-12-30---p0-multibank-image-generation-and-software-smoke-test). Physical programming and cabinet testing remain pending.

**2026-12-30 P0 emulation progress:** All four games in the alternate Ice Climber (`iceclimba`) build booted and entered gameplay in matched MAME drivers and one shared RP2C04-0004 instance without special input overrides. The original B-1 input dependency was reproduced and diagnosed separately. Logical bank-selection testing passed; exhaustive control testing remains partial, and no physical hardware test has occurred. At that stage the alternate build became the preferred reference candidate. The separate Tetris, Battle City and Star Luster experiments have since been completed. See [MAME bank-selection results](docs/hardware/reversible-modernization.md#2026-12-30---mame-logical-bank-selection-validation).

**2026-12-30 final P0 emulation:** The preferred four-game configuration is now `suprmrio`, `iceclimba`, `excitebkj` and `vstetris` (FF/FF padding), using one fixed RP2C04-0004 PPU and logical DIP `0xD0`. All four entered active gameplay with correct colors and ordinary controls, including an Excitebike Challenge 1 completion and 58 Tetris lines cleared. The complete seven-game, eight-setting palette sweep produced 56/56 playable cases, 36 with correct colors. All 24 bank slices and six programming image hashes passed; the two-signal design remains the preferred physical prototype. See [final P0 results and hashes](docs/hardware/reversible-modernization.md#2026-12-30---final-p0-tetris-candidate-and-emulation-validation) and the [complete palette matrix](docs/hardware/vs-rom-ppu-compatibility.md#2026-12-30---completed-fixed-ppu-palette-matrix). No physical programming or cabinet operation has been performed.

**2026-12-31 hardware-stage decision:** The software testing session is complete. The earlier Clu Clu Land build will remain a preserved software reference rather than an intermediate hardware burn. The next milestone is programming and independently verifying the existing Tetris FF/FF candidate, starting physical runtime validation with SMB bank 0. [P0 hardware-stage decision](docs/hardware/reversible-modernization.md#2026-12-31---p0-hardware-stage-decision). Physical programming and cabinet operation remain pending.

**2026-12-31 physical programming:** All six preferred 27C256 images were programmed and independently read back, with 6/6 SHA-256 matches (192 KiB covering 24 bank slices). See the [physical programming record](docs/hardware/eprom-programming-notes.md#2026-12-31---p0-replacement-eprom-programming-and-physical-readback). The next milestone is building and validating the no-cut P1 power and A/V breakout to bypass the original PSU and CRT; socket-adapter installation and cabinet runtime testing remain pending.

## Prior Nintendo machines

This project is the first Nintendo arcade restoration I am documenting as a preservation-oriented workflow. The earlier machines below were owned, repaired, restored, or maintained before I kept formal preservation notes, so their details are reconstructed from memory and surviving machine context.

Those machines shaped the approach used here: verify power before startup, respect rare Nintendo-specific components, preserve original ROM contents, avoid unnecessary mechanical strain, and document the work while it is happening.

### Nintendo Red Tent

I previously owned a Nintendo Red Tent cocktail cabinet. The machine had a blown power supply. From memory, it was likely not configured correctly for 100-120V input, which resulted in PSU failure.

I do not have a complete troubleshooting log from that repair. What I do remember is performing a wiring overhaul afterward to ensure the correct voltage rails were routed properly across the boards.

The main lesson carried forward from that machine is simple: Nintendo arcade hardware should not be powered casually until input configuration, PSU behavior, harness condition, grounding, and board voltages are verified.

### Nintendo PlayChoice-10

I also previously owned a Nintendo PlayChoice-10. That machine did not require a full overhaul.

Most of the work was physical and contact-related: button issues, contact cleaning, and restoration of high-use connection points. Its condition was consistent with a machine that had spent time in a high-humidity environment.

The PlayChoice-10 sits in the same broader Nintendo arcade lineage as the VS. UniSystem, but the restoration needs were much lighter than the current cabinet.

### Super Mario Bros. pinball

I also maintain a Super Mario Bros. pinball machine that I acquired over a decade ago. It was restored before I kept formal project logs, so the details are reconstructed from memory and current machine state.

Known restoration work included:

- Cold solder joint repair
- Power supply troubleshooting
- DMD cutout repair
- Dead diode and transistor replacement
- Full LED conversion
- Full solenoid and flipper rebuilds
- Playfield cleaning, wax, and polish
- New silicone flippers and rubbers throughout

The machine remains in regular playable condition and is often played by shop visitors. Unlike a static collectible, it is part of the working shop environment.

These earlier machines explain the conservative workflow used on the current UniSystem cabinet. The goal is not just to make the cabinet turn on. The goal is to preserve original ROM contents, avoid unnecessary mechanical stress on rare parts such as the PPU, validate power and grounding before startup, and record the process while the work is still happening.

## Repository layout

```text
docs/
  work-log.md             Chronological restoration and bench work
  hardware/               EPROM, ROM, PPU, and compatibility references
scripts/
  Build-UniSystemROMs.ps1 Interactive ROM-bank builder and readback verifier
  mame/                   Validated logical bank-selection and gameplay harness
  README.md               Usage, local ROM directory layout and examples
  SHA256SUMS.txt          Published tool integrity references
```

## Photos

Initial acquisition and inspection photos:

https://photos.app.goo.gl/nQhC1So1yUntDKtJA
