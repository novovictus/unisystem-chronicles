# Toolchain, provenance and reproducibility tracker

Audit date: 2027-01-01. Scope: P0 through Side Quest 03B, including its endurance supplement. This is a living tracking document, separate from the engineering results and physical implementation roadmap.

**Status:** The published P0 builder and historical MAME harness are documented and their 11 published checksums were verified. Later research results are documented, and the corresponding detailed scripts, manifests, logs and evidence are preserved in the owner's private research archive. They are not all reproducible from this repository alone. This tracker distinguishes executed tools, project-authored implementations, consulted work and outstanding publication tasks. It is not a claim of original invention or an authorization to redistribute third-party material.

## 1. Implementation inventory

| Component | Role and provenance | Publication status |
| --- | --- | --- |
| Original `Build-UniSystemROMs.ps1` | Project-authored PowerShell 7 builder; catalog, exact source matching, socket-specific bank assembly, manifests, readback verification | Published, exact tested hash; see [script instructions](../../scripts/README.md) |
| `scripts/mame/p0_plan.json` | Project-authored declarative description of the historical four-bank alternate-Ice-Climber/Clu Clu Land configuration; pins source and completed-image hashes | Published; not the final Tetris configuration |
| `run_vs_bank_test.py`, `vs_bank_switch.lua` | Project-authored Python launcher and embedded MAME Lua selector; native audits, temporary archives, region projection, byte checks, reset and screenshots | Published historical P0 scope |
| `gameplay_runner.py`, `gameplay_followup_runner.py`, `gameplay_speed_runner.py` and corresponding Lua scripts | Project-authored gameplay schedules, cabinet input events, screenshot and follow-up probes | Published historical P0 scope |
| `test_synthetic.py` | Project-authored ROM-free synthetic tests for the harness; optional Lua shared-library dependency | Published |
| Final P0 Tetris / extended compatibility | Revised bank plan, partial-layout padding, DIP sweeps and gameplay validation | Results documented; separate private harness |
| SQ01 | Native positive controls, static motherboard projections, mapper tracing and special-layout experiments | Results documented; separate private harness |
| SQ02 / SQ02B | 27C512 build and verify workflow, eight-bank traversal, intentional address faults, DIP and audio tests; From Below visual-control player | Results documented; separate private harness |
| SQ03 | Independently written restricted NES header/payload parser and lossless socket converter; native libretro controls, palette, control, CHR and mirroring comparisons | Results documented; separate private harness |
| SQ03B | Passive P2 serial-input model; genuine CPU polling and watchdog scheduler; SRAM/reset/switching, nametable, DIP, audio and homebrew diagnostics; endurance runner | Results documented; separate private harness |

The owner defined the hardware architecture, supplied the ROM collection and cabinet dumps, and commissioned the experiments. Robot/ChatGPT developed and ran the independent test and conversion implementations under that direction; the original P0 builder was developed in the project's primary conversation. Stock emulators, their drivers and community/hardware documentation remain upstream work. The later harnesses are not official MAME test suites.

## 2. Executed tools and pinned identities

| Tool | Observed version or identity | Actual use |
| --- | --- | --- |
| [PowerShell](https://github.com/PowerShell/PowerShell) | 7.6.10 | P0 builder and verification; separate eight-bank builder workflow |
| [Python](https://www.python.org/) | 3.12.16 for published P0 tests; exact per-phase versions to inventory | Orchestration, ZIP/XML/JSON/CSV parsing, independent binary checks, native core host, test scheduling |
| [MAME](https://github.com/mamedev/mame/tree/mame0276) | 0.276, Debian package 0.276+dfsg.1-1+deb13u1, stock Lua-enabled executable | Native ROM audits and VS emulation; no executable or upstream source modifications |
| [Lua](https://www.lua.org/) | Embedded MAME Lua runtime; optional 5.3/5.4 shared library for P0 synthetic checks | In-process emulated device inspection, memory region operations, input events, timestamps and machine reset |
| [Mesen](https://github.com/SourMesen/Mesen), Sour and contributors | libretro core 0.9.9 | Independent native NES reference, including From Below. Standalone Mesen 2.1.1 was attempted in headless mode but did not supply the successful baseline. |
| [FCEUmm](https://github.com/libretro/libretro-fceumm) / [libretro](https://www.libretro.com/) | Local native core build reports SVN, exact revision to recover | Independent Lode Runner cross-check after Mesen input result was inconclusive; unchanged NES image |
| [cc65](https://github.com/cc65/cc65) | Debian package 2.19-2 (ca65/ld65 banners V2.18) | Rebuilt the supplied Thwaite source twice for each of its two author configurations; identical outputs per configuration |
| Python standard library, [NumPy](https://numpy.org/), [Pillow](https://python-pillow.org/), SDL/headless runtime | Recover exact package versions and options from preserved logs | Numerical PCM, images, comparisons, headless execution. Native audio was measured, not replaced. |
| Report-generation tooling | Recover exact versions used per report | Tables, screenshot contact sheets, document/PDF rendering and evidence packaging; not emulator functionality |

Record more exact versions only when supported by captured logs, not guessed from currently installed software.

### Known SHA-256 identities

| Artifact | SHA-256 |
| --- | --- |
| Original PowerShell builder | `1e12eb636d6eec7ad5c991219174bb7c2f265513ba1f655df6356f22a1933ee4` |
| MAME executable used in the side quests | `b2dc14200a8318a5e123ad58491e68a4473fd14cfafd2e075c40600ad38cdf86` |
| Mesen libretro core | `7581ff17b3f4c8d57c5495733128c9709f9e65e3d1af3b81e7519be9376c3e18` |
| FCEUmm fallback core | `6950f1900e3734887f75fb2dad52b6eaa4b6c37829b2335716128c577834d1e0` |
| SQ03B endurance `watchdog_extended.lua` | `3d4690a42832548c526821510f5fe3988433f2bbc21c5383dd52ab290e3d475d` |
| SQ03B endurance `run_watchdog_extended.py` | `893a74b203b8e9a4a06d80e59b46724890109e8de3f04589f5c0f7fa64506703` |

See [published SHA256SUMS](../../scripts/SHA256SUMS.txt) for the historical harness. Keep hashes associated with the phase and actual tested revision. These identities are not instructions to retrieve redistributed game ROMs.

## 3. Technical boundaries of the implementation

- **ROM assembly:** Each physical socket gets its own image; successive 8 KiB slots represent games, selected by A13/A14 (27C256) or A13/A14/A15 (27C512). Six full-device images are verified independently at the slice and whole-image levels. Explicit padding is synthetic and identified, never represented as a source ROM. Simulated readback is distinct from an actual programmer dump.
- **MAME validation:** Python stages only verified local material and runs `-listxml` and `-verifyroms` for native drivers. Lua projects selected 8 KiB windows into an already-running stock host's PRG/CHR regions, verifies bytes and requests reset. Native boot, fixed-host projection, ordinary input, separate diagnostics, and physical hardware are distinct test categories.
- **NES conversion:** The header is parsed for mapper, PRG/CHR lengths, trainer, timing and mirroring metadata. Supported NROM-128 PRG is duplicated exactly into both 16 KiB halves; NROM-256 PRG splits directly across 6D/6C/6B/6A ($8000–$FFFF). Original CHR goes into 8B, with separately specified identical mirror or FF filler for 8A. No game instructions, vectors, graphics or palette requests are rewritten. Mapper-3 references were tested natively, not misrepresented as mapperless conversions.
- **Physical fidelity:** MAME's stock UniSystem driver uses a MAIN-side model and omits the secondary watchdog. The separate P2 diagnostic models only the missing fourth serialized controller bit (NES Start on CPU D0, not CPU D3); it does not modify game-state RAM. The watchdog harness observes actual CPU reads of $4017 and uses emulated time and a scheduler deadline via `emu.wait()` to request soft reset on expiration. Its reset is not literal assertion of both real CPU/PPU reset pins. Nametable aliasing and unsafe bank-switch schedules are distinct diagnostic models, not proposed stock behavior.
- **Evidence:** Real screenshots, input event logs, control responses, program-space traces, independently checked image slices, and measured mixer PCM peak/RMS/nonzero samples. A PNG, emulator exit, audio-register accesses, or title screen alone does not establish gameplay. Headless, faster-than-real-time execution does not shorten emulated time. Endurance specifically demonstrated 15:58.427 active-input and 10:06.505 idle per title, not 15 minutes exclusively in live gameplay.

## 4. Upstream credits and reference register

### Executed software / implementation references

- MAME project and contributors. The tagged [VS System driver](https://github.com/mamedev/mame/blob/mame0276/src/mame/nintendo/vsnes.cpp) credits Pierpaolo Prazzoli, Brad Oliver and Fabio Priuli. The tagged [PPU implementation](https://github.com/mamedev/mame/blob/mame0276/src/devices/video/ppu2c0x.cpp) credits Ernesto Corvi, Brad Oliver and Fabio Priuli, with other device contributions acknowledged in its source. Preserve upstream copyright and license notices if applicable; no upstream emulator source or binary is distributed here.
- MAME [command-line documentation](https://docs.mamedev.org/commandline/commandline-all.html), [Lua scripting reference](https://docs.mamedev.org/luascript/index.html), and tagged [Lua engine](https://github.com/mamedev/mame/blob/mame0276/src/frontend/mame/luaengine.cpp) provided the APIs and scheduler semantics. Driver/PPU source is authority for the stock modeled behavior, not proof of physical device equivalence.
- Sour and the Mesen contributors; FCEUmm's upstream contributors (including BERO, Xodnizel and CaH4e3; consult its full authors list); the libretro project; cc65 contributors. See links and test roles above.
- Credit the respective PowerShell, Python, Lua, NumPy, Pillow and SDL projects for the execution/analysis tools. Confirm individual later-phase library versions before pinning them in a dependency lockfile.

### Hardware, community research and prior art consulted

- **Nintendo**, original VS. System motherboard [schematic scan](https://www.nesdev.org/VSSCHEM.pdf) (MDS-02-CPU drawing, dated 1984-01-14) and [wiring scan](https://www.nesdev.org/VS_Wiring.pdf), preserved by NESdev. The actual restoration board is MDS-01-CPU; do not conflate the scan and physical board.
- **NESdev community**, [VS System](https://www.nesdev.org/wiki/Vs._System), [NES controller serial protocol](https://www.nesdev.org/wiki/NES_controller), [iNES mapper 99](https://www.nesdev.org/wiki/INES_Mapper_099), [P2 schematic/harness discrepancy discussion](https://forums.nesdev.org/viewtopic.php?start=45&t=17213), [watchdog discussion](https://forums.nesdev.org/viewtopic.php?t=21337). Attribute specific discussion contributions by their original handles when verified; do not invent identities.
- **Texas Instruments**, [SN74LS165A](https://www.ti.com/lit/ds/symlink/sn74ls165a.pdf), [SN74LS123](https://www.ti.com/product/SN74LS123), [TMS27C256 datasheet](https://deramp.com/downloads/mfe_archive/050-Component%20Specifications/Texas%20Instruments/Memory%20Components/TI%20TMS27C256.pdf). **STMicroelectronics**, [M27C512 datasheet](https://www.mantech.co.za/Datasheets/Products/M27C512_ST.pdf). These support pin-function and circuit research, not electrical signoff.
- **PAR / Riemen** [VS chips](https://playchoice.riemen.net/vs_chips.html); **John's Arcade** [PPU information](https://www.johnsarcade.com/nintendo_vs_ppu_info.php); **Mike's Arcade** [VS connector pinout](https://mikesarcade.com/cgi-bin/spies.cgi?action=url&page=VS_System.html&type=pinout).
- **Dan Van Derveer (cyberkni)**, [NESToVSRoms](https://github.com/cyberkni/NESToVSRoms) (2015) and [compatibility list](https://github.com/cyberkni/NESToVSRoms/wiki/Game-Compatibility-List). The historical utility was statically reviewed, not executed or copied into the converter. Legacy Python 2 behavior, incomplete safety checks and padding/mapping choices were reasons to use a narrow independent implementation.
- **Shawn Crawford**, [NES Mapper Reader](https://github.com/sleepy9090/nesmapperprogram); **KLOV contributors**, [NES games on Nintendo Uni/DualSystem boards](https://forums.arcade-museum.com/threads/nes-games-on-nintendo-uni-dualsystem-boards.335031/). Prior-art references; no claim these tools were executed.
- **Matt Hughson**, [VS porting article](https://www.matthughson.com/2021/02/18/converting-an-nes-game-to-a-vs-system-game/) and [From Below VS corrected release](https://mhughson.itch.io/from-below/devlog/212810/vs-system-beta-0100-critical-fix). Developer-provided corrected archive from the owner's local collection was actually validated and tested; the article provided architecture and behavior context. Do not confuse From Below's native VS port with project-authored NES conversion.
- Commercial and community multigame prior art, including HighScoreSaves, Multi VS Lite, VS Switcher, VS Interchanger and Vector Labs, is already recorded in [reversible modernization](reversible-modernization.md#independent-development-and-related-prior-art). Future cartridge-reader/ROM-emulator references are catalogued in [side-side quests](side-side-quests.md); those are not current implemented dependencies.

### Homebrew authorship

The supplied homebrew was tested as third-party software, not created by the project. Credit the original authors according to their supplied README/manual/license:

- Shiru: LAN Master, Lawn Mower, Chase; Alter Ego NES implementation (original by Denis Grachev, music by Kulor); Zooming Secretary (Shiru and Alexei "PinWizz" Bespalko).
- Damian Yerrick (pinobatch): Thwaite, including the author-supplied source and build configurations; respect accompanying credits and source license.
- Morphcat Games: Micro Mages.
- Matt Hughson: From Below VS, as above.

Verify the complete original attribution and usage terms for each title before any public redistribution; testing user-supplied files does not establish redistribution permission. Commercial games, ROM dumps, generated programming binaries, private archive links and game audio are outside the public deliverable set. No blanket license is claimed for third-party game content.

## 5. Publication and maintenance checklist

- [x] P0 builder, historical MAME harness, SHA-256 list and reproduction commands published; checksums independently verified (11/11).
- [x] Clearly identify historical Clu Clu Land harness vs final Tetris P0 and distinguish later experiments.
- [x] Record principal authors, upstream credit, hardware references and private-versus-public artifact boundary in this tracker.
- [x] Preserve engineering results and endurance qualifications in [reversible modernization](reversible-modernization.md); no modification to originals.
- [ ] Inventory exact later-phase script names, hashes, run configurations, CLI options, packages and tool revisions from private evidence. Include native host core build provenance and per-phase Python/Lua versions; preserve known failures and corrected diffs.
- [ ] Decide whether and how to publish sanitized standalone SQ01–03B source, ROM-free fixtures, expected schemas and reproduction instructions. Keep each phase versioned separately; avoid committing ROMs, programming files, private absolute paths, credentials or private evidence URLs.
- [ ] Clarify licensing for project-authored scripts and documentation; preserve required notices for any third-party code actually incorporated. Do not choose a license for the owner without approval.
- [ ] Verify individual community contributor handles and complete homebrew credits where source documentation permits; retain source links and access/context notes.
- [ ] Link this tracker from the main README and scripts README when integrating the documentation.
- [ ] For future tests, capture executable/package identity, script hash, declared host driver/PPU/palette, ROM source identities, configuration and diagnostics, commands, exit status, independent checks and exact artifact manifest as part of each run.

No outstanding documentation task changes the accepted P0 programming files or implies electrical qualification of the experimental eight-bank builds.

## 2027-01-02: SQ04 / SQ04B evidence and data catalog

The compatibility survey used MAME 0.276 VS motherboard emulation and independent NES native baseline checks (Nestopia libretro 1.50). Original illustrated reports, detailed test scripts and logs, archive inventories and source/output hash manifests were preserved in the research evidence collection. The [SQ04/SQ04B record](side-quest-04-nes-compatibility.md) points to metadata extracts of the complete final title/variant results, priority endurance, short-test, delta and source-integrity tables plus the original evidence manifests. The [catalog and presets](../../scripts/catalog/README.md) are data only and do not modify the existing validated P0 tooling. The future menu-driven engine and additional physical validation remain deferred.
