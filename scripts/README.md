# UniSystem ROM builder and MAME validation tools

These tools assemble and validate replacement EPROM images for the original Nintendo VS. System motherboard ROM sockets. The physical approach is described in [Reversible Modernization](../docs/hardware/reversible-modernization.md). The tools do not operate an EPROM programmer or alter a cabinet.

## Requirements

- PowerShell 7 or later for the ROM builder (tested with 7.6.10).
- Python 3.9 or later, standard library only, and a regular MAME build with Lua support for the optional emulation harness (tested with Python 3.12.16 and MAME 0.276).
- Locally available, verified ROM dumps in the layout below. MAME also requires the matching palette data; if that is absent, the harness stops with the missing identity. All source ZIPs and original dumps remain unchanged.
- Six compatible 27C256 replacement EPROMs, a suitable programmer and a separately verified socket-adapter/selector design for eventual physical use. No hardware has yet been validated by these scripts.

## Repository and local directory structure

The repository contains the tools and reference hashes. Keep the ROM collection, generated images, programmer readbacks and emulator results in a **separate local working directory**. It does not need to be on Google Drive. The script can be run from any directory using the Root parameter.

Example:

```text
unisystem-chronicles/
  scripts/
    README.md
    Build-UniSystemROMs.ps1
    mame/
      p0_plan.json
      run_vs_bank_test.py
      vs_bank_switch.lua
      test_synthetic.py
      gameplay_runner.py
      vs_gameplay.lua
      gameplay_followup_runner.py
      vs_gameplay_followup.lua
      gameplay_speed_runner.py
      vs_gameplay_speed.lua
    SHA256SUMS.txt

local/
  Backup/
    SMB4_BU/                  Optional original cabinet backup (see below)
    Test/                     Pass this directory as -Root / --test-root
      RP2C04-0001/
        4ROMs/vstetris.zip
        6ROMs/btlecity.zip
        6ROMs/vspinbal.zip
        Daughterboard-Mapper/
        Daughterboard-Mapper-LightGun/
        DualSystem/
        LightGun/
      RP2C04-0002/
        6ROMs/
        5ROMs-SpecialControls/
        7ROMs-Special/
        Daughterboard-Mapper/
        DualSystem/
      RP2C04-0003/
        6ROMs/
        Daughterboard-Mapper/
        DualSystem/
      RP2C04-0004/
        6ROMs/
          suprmrio.zip
          iceclimb.zip        Parent may supply matching CHR members
          iceclimba.zip       Preferred alternate Ice Climber revision
          excitebkj.zip
          cluclu.zip          May supply shared RP2C04-0004 palette
        DualSystem/
      2C03-Family/
        6ROMs/starlstr.zip
        DualSystem/
        LightGun/
      RC2C05-01/6ROMs/
      RC2C05-02/5ROMs/
      RC2C05-03/LightGun-Mapper/
      RC2C05-04/Daughterboard-Mapper/
      EPROM_Builds/            Created by the builder
        <timestamp>_SUB_RP2C04-0004_<id>/
    Dumps/                    Create separately for actual programmer readbacks
    MAME_runs/                Create separately for emulation results
```

Directories not needed for a selected game can be omitted. Use the exact directory names and ZIP basename expected by the builder's embedded catalog. Its catalog lists the PPU, category, set identifier and whether the corresponding source is selectable, experimental, blocked or missing. A game supporting multiple PPUs remains stored under its original catalog PPU.

The optional sibling SMB4_BU directory is a **cabinet-specific** archive of the six verified original MDS-SM4 dumps. Its raw filenames and expected hashes are hard-coded in the catalog for this restoration. Another cabinet's dump should not be renamed to pretend it matches. For general use, select the catalogued MAME set from a verified local ZIP. A split set may lack common members; the builder can ask permission to search other catalogued local ZIPs for exact SHA-1 matches. It never guesses a match by name.

The MAME launcher scans local PPU/category ZIP directories and any root-level ZIPs to resolve exact SHA-1 and size matches, including palette files. The PowerShell builder expects the catalogued PPU/category paths. The repository contains no ROM dumps or programming images.

## PowerShell builder

The published builder is the exact unmodified script used in the December 30, 2026 software, alternate-Ice-Climber and final Tetris-candidate tests. SHA-256: `1e12eb636d6eec7ad5c991219174bb7c2f265513ba1f655df6356f22a1933ee4`.

Open PowerShell 7 in the repository root. Adjust the local library path as needed.

```powershell
$root = 'D:\Arcade\Backup\Test'

# Synthetic tests; does not need game ROMs.
pwsh -NoProfile -File .\scripts\Build-UniSystemROMs.ps1 -Mode SelfTest

# Report available sets, missing sources and blocked configurations.
pwsh -NoProfile -File .\scripts\Build-UniSystemROMs.ps1 -Mode Catalog -Root $root

# Interactive build.
pwsh -NoProfile -File .\scripts\Build-UniSystemROMs.ps1 -Mode Build -Root $root
```

On Linux/macOS, use your local paths and forward slashes. PowerShell 7 is separate from legacy Windows PowerShell; the builder can be run on a modern computer and the resulting .bin files transferred to a separate programmer system.

### Preferred P0 build

For the final Tetris candidate, enable the catalogued partial-ROM layouts:

```powershell
pwsh -NoProfile -File .\scripts\Build-UniSystemROMs.ps1 -Mode Build -Root $root -AllowPartial
```

Choose the installed RP2C04-0004 PPU, SUB side and the following games by their displayed **set identifiers**, not by a hard-coded menu number (menu order depends on locally present sets):

| Bank | A14 | A13 | Offset | Set |
| --- | --- | --- | --- | --- |
| 0 | 0 | 0 | 0x0000 | suprmrio |
| 1 | 0 | 1 | 0x2000 | iceclimba |
| 2 | 1 | 0 | 0x4000 | excitebkj |
| 3 | 1 | 1 | 0x6000 | vstetris |

**Important:** The original tested builder retains the historical default iceclimb (IC4-4 B-1) for bank 1. Explicitly select iceclimba instead, and verify the displayed bank plan before confirming the build. The original default's additional input dependency was identified by MAME testing. Also explicitly select `vstetris` in bank 3, rather than `cluclu`; the original FF/FF builder output was validated under emulation. See the [emulation findings](../docs/hardware/reversible-modernization.md#2026-12-30---mame-logical-bank-selection-validation).

The two common selector bits address four 8192-byte slices inside each 32768-byte EPROM image. The canonical SUB-socket order in the MAME regions is 6D, 6C, 6B, 6A for PRG and 8B, 8A for CHR. MAIN selection renames the corresponding outputs to 1A through 1D, 2A and 2B; this has not been tested on the physical MAIN half.

The builder pauses to review the bank plan, confirms exact input identity, verifies each assembled bank, then requires BUILD before creating a new uniquely named output directory. It writes six 32768-byte binary files plus:

| File | Purpose |
| --- | --- |
| BankPlan.csv | Game/bank selection and source locations |
| Sources.csv | 24 source identities, hashes and padding status |
| Images.csv | Six complete-device hashes |
| Manifest.json | Machine-readable plan, source and image manifest |
| BUILD_COMPLETE.txt | On-disk assembly verification and completion marker |

Use only the six .bin files as programmer inputs. Preserve the manifest and completion marker with the reference images.

The optional `-AllowPartial` flag exposes explicitly catalogued four/five-ROM layouts. Missing sockets are represented by 0xFF padding and tagged PAD_FF. Such a generated slice is not equivalent to an electrically empty socket. Titles needing mapper or protection hardware, light guns or a different architecture may be blocked. The catalog's selectable status indicates **software assembly eligibility**, not proven cabinet compatibility. The final P0 build uses exactly two synthetic PAD_FF slices (6D and 8A, bank 3). The [final P0 hashes and population results](../docs/hardware/reversible-modernization.md#2026-12-30---final-p0-tetris-candidate-and-emulation-validation) provide the verification target. Logical DIP `0xD0` is recommended under emulation; [physical polarity remains unverified](../docs/hardware/vs-rom-ppu-compatibility.md#preferred-common-dip-for-p0). The earlier six-ROM reference remains reproducible by selecting `cluclu` instead of Tetris; it is retained as a software control, not an intermediate planned hardware burn. The next physical test will use the final Tetris build.

**Slalom catalog caution (separate exploratory research):** the existing catalog maps the single CHR member to 8A based on the chip label. The [Side Quest 01 emulation study](../docs/hardware/side-quest-01-architectural-compatibility.md#slalom-logical-chr-placement) found coherent gameplay only with the original data in the lower logical CHR bank, corresponding to 8B in the shared SMB model. The physical placement remains unverified; do not treat the current catalog output as a validated Slalom programming candidate. This does not affect the preferred P0 build. The builder itself is unchanged.

### Verify independent physical readbacks

After programming, dump each chip independently into a separate directory under the exact corresponding filename (for example 6A_27C256.bin). Do not use copied programming files as evidence of physical readback.

```powershell
$build = 'D:\Arcade\Backup\Test\EPROM_Builds\YOUR_COMPLETED_RUN'
$dumps = 'D:\Arcade\Backup\Dumps'
pwsh -NoProfile -File .\scripts\Build-UniSystemROMs.ps1 -Mode Verify -Root $root -RunDirectory $build -DumpDirectory $dumps
```

The verifier validates the saved reference images against the build manifest, checks full-size readbacks and each 8 KiB slice, identifies missing or corrupted devices/banks and writes a uniquely named Verify_*.csv report in the reference run directory. Failure returns exit code 1. No hardware is controlled. The positive and intentional corruption cases were tested using simulated readbacks; actual programmer verification remains pending.

## MAME test harness

**Harness scope:** the published MAME plan and runners remain pinned to the earlier four-game reference (`suprmrio`, `iceclimba`, `excitebkj`, `cluclu`), not the final Tetris build. Reproduce those tests using that earlier bank plan and its exact image hashes. The separate final Tetris and extended DIP harnesses/results are retained as research evidence and are not included in this baseline harness.

The MAME files are the tested alternate-Ice-Climber versions, including the corrected MAME `-inipath` option, forward and reverse cycles, and the standard-input gameplay experiments. The plan deliberately pins the six full image SHA-256 values, all 24 reference SHA-1 values, socket/region layout and exact game selections. It is **not a generic arbitrary-ROM emulator**: other arrangements or partial-ROM games require a separate, explicitly verified plan and compatible code.

The Python launcher performs image and slice validation, compares installed MAME -listxml definitions, stages temporary native archives from the local library, and runs MAME's own ROM audits. Lua projects each selected slice from the six intact images into the emulated PRG/CHR regions, checks every byte and requests a soft reset. Native CHR bank selection remains in place.

### Boot and switching tests

From the repository root (Linux example):

```bash
ROOT=/path/to/Backup/Test
IMAGES=/path/to/Backup/Test/EPROM_Builds/YOUR_COMPLETED_RUN
MAME=/usr/games/mame
OUT=/path/to/Backup/MAME_runs
mkdir -p "$OUT"

python3 scripts/mame/run_vs_bank_test.py --mame "$MAME" --test-root "$ROOT" --images "$IMAGES" --output "$OUT/boot_600" --mode both --frames 600 --headless
python3 scripts/mame/run_vs_bank_test.py --mame "$MAME" --test-root "$ROOT" --images "$IMAGES" --output "$OUT/boot_1800" --mode both --frames 1800 --headless
```

On Windows use `py -3` and the corresponding local paths to MAME and the directories. Each output directory must not already exist. If headless snapshots fail, use a display session or Xvfb, omit --headless and optionally add --mame-arg=-window. In the tested Linux environment, SDL dummy video and local writable configuration directories worked. Use absolute paths.

The both mode performs four matched-driver cases plus shared-instance forward (0,1,2,3,0) and reverse (0,3,2,1,0) cycles. Other modes isolate matched or cycle cases. Review the individual mame.log files, MAME XML/audit evidence, summary.json and real screenshots. Automated PASS means ordered logs, region readbacks, capture and exit checks passed; visual acceptance remains manual.

### Gameplay tests (optional)

These experimental runners are the exact scripts used to acquire ordinary cabinet-equivalent input and gameplay evidence for the earlier Clu Clu Land reference configuration. They use deterministic frame-based inputs, no special B-1 input override, and headless MAME. Run with the same absolute local paths from above:

```bash
python3 scripts/mame/gameplay_runner.py --mame "$MAME" --root "$ROOT" --images "$IMAGES" --output "$OUT/gameplay"
python3 scripts/mame/gameplay_followup_runner.py --mame "$MAME" --root "$ROOT" --images "$IMAGES" --output "$OUT/gameplay_followup"
python3 scripts/mame/gameplay_speed_runner.py --mame "$MAME" --root "$ROOT" --images "$IMAGES" --output "$OUT/gameplay_speed"
```

The first runner tests four matched games and the shared sequence 0,1,2,3,0,3,2,1,0. The follow-up allows longer Ice Climber introduction/Clu Clu Land start timing, and the speed test targets Mario and Excitebike. Each has a corresponding Lua input and snapshot schedule.

Inspect every case's exit status, VSBANK SELECT/READBACK_OK/DONE and INPUT/SHOT log markers, and actual before/after images. Unlike the boot launcher, the preserved gameplay runners only print each process exit status; a zero runner exit alone does not establish that every case passed. Confirm active gameplay and meaningful control responses visually. Some individual button effects and two-player behavior remain unverified.

### Synthetic test

```bash
python3 scripts/mame/test_synthetic.py
```

This optional offline test uses a Lua 5.4 or 5.3 shared library on Linux and fake MAME regions; it needs no real MAME or game data. It checks a complete forward bank cycle, missing-marker rejection, source hash lookup and corrupt image rejection. It does not generate real gameplay screenshots. The published synthetic test was rerun successfully against the alternate selector.

### Interpretation and limitations

The harness models the logical effect of the two common external address bits by writing selected contents into emulated memory regions. It does not reproduce EPROM electrical behavior, tri-state/open-bus conditions, actual pin isolation, reset circuitry, timing or physical power cycling. Matched-driver boots have the native data already loaded, so the shared-instance cycles and independent byte checks provide the additional switching evidence. A working game in the emulator is not proof of electrical compatibility.

See the [results and limitations](../docs/hardware/reversible-modernization.md#2026-12-30---mame-logical-bank-selection-validation) and [compatibility notes](../docs/hardware/vs-rom-ppu-compatibility.md). Extended DIP/padding experiments are not part of this baseline harness.

References: [MAME 0.276 VS driver](https://github.com/mamedev/mame/blob/mame0276/src/mame/nintendo/vsnes.cpp), [MAME CLI](https://docs.mamedev.org/commandline/commandline-all.html), [Lua core](https://docs.mamedev.org/luascript/ref-core.html), [memory regions](https://docs.mamedev.org/luascript/ref-mem.html), [device/screen API](https://docs.mamedev.org/luascript/ref-devices.html).

## Future NES candidate catalog (data only)

The [validated-title catalog and proposed presets](catalog/README.md) capture SQ04/SQ04B emulation findings for a conditional eight-bank 2C03-compatible NES expansion. The CSV and JSON are planning data only, not supported inputs to the existing P0 builder. A future menu-driven custom configuration engine is specified there; no engine or new programming images have been implemented. See the [survey evidence and limitations](../docs/hardware/side-quest-04-nes-compatibility.md).
