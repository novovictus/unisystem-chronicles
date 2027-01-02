# Side Quest 04 / 04B: expanded NES conversion compatibility survey

Completed 2027-01-02. **Survey execution PASS; collection-wide compatibility PARTIAL PASS. Emulation only.** The original P0 VS four-game ROM set, physical EPROMs and harness scope are unchanged.

## Common test profile

MAME 0.276 subordinate VS motherboard model with 2C03-compatible RGB PPU, original RP2A03 CPU, fixed logical DIP 0x00, stock four-screen nametables, common passive P2 Start/Select interface modeled in emulation, nominal 1200 ms watchdog (genuine $4017 polling; no watchdog bypass). Native NES baselines and actual gameplay, rendering, input, audio and reset evidence were used when available. Distinct P2 response was not established for every title. The earlier SQ03B eight-title endurance results remain applicable to the corresponding preferred variants, and longer known timing gaps must not be overwritten by short runs.

A clean pass means no additional *game-specific* circuitry in that common conditional model, not stock cabinet operation or proof of electrical compatibility. The later proposed 8-bank platform requires separately acquired 2C03-compatible PPU, common passive controller interface and socket-based A13/A14/A15 selection. Physical validation, programming, installation, power/reset timing and electrical tolerances are explicitly deferred pending hardware acquisition. No mapper, mirroring, watchdog or bank-dependent DIP changes are justified for the recommended pool.

## Survey results

| Class | Interpretation | SQ04 variants | SQ04 titles | SQ04B variants | SQ04B titles |
|---|---|---:|---:|---:|---:|
| A | Clean under modeled common profile (reserve possible) | 48 | 33 | 60 | 42 |
| B | Mirroring / passive dependency | 8 | 6 | 16 | 12 |
| C | Active circuitry / functional dependency | 12 | 10 | 24 | 22 |
| D | Mapper, CHR RAM, size or architecture dependency | 121 | 70 | 144 | 86 |
| U | Inconclusive/reference | 12 | 5 | 23 | 7 |
| Total | Distinct classification counts | 201 | 124 | 267 | 169 |

SQ04 completed 144 MAME cases. The 04B expansion examined 267 source files, including 68 in ROMsv2, 66 newly distinct whole-file variants and two exact duplicates (Magi Cube and Marble Madness). It ran 66 new native baseline attempts and 78 completed new short VS test cases; 43 additional direct NROM candidates were individually projected. The final classification counts refer to preferred title classification and all variants, not a count of playable ROM filenames.

SQ04 established Virus (1989 prototype) and Elevator Action as clean paths, including independent game-state comparison for Elevator Action. Galaga, 1942 and Championship Lode Runner require a mirroring change and remain out of scope; F1 Race, BurgerTime, Balloon Fight and several homebrews fail nominal watchdog criteria.

Ten additions in SQ04B: 10-Yard Fight (Japan Rev 1), Chack'n Pop, Geimos, M.U.S.C.L.E., Popeye no Eigo Asobi, Star Force (Japan), Super Tetris II, Urban Champion, Volguard II and Volleyball. The preferred revision matters: USA/Europe 10-Yard Fight expired and USA Star Force is a CNROM variant. Magi Cube's redownload was identical and native initialization exhibited an apparent IRQ loop; this is inconclusive rather than a demonstrated VS failure. Galaxian's header could be normalized without changing its payload, but horizontal mirroring remained necessary. Banana, Exerion II and the Superman prototype depend on cartridge-specific mapping; none qualify for the clean pool.

## Priority endurance shakedown

Each of the four runs accumulated at least 30 minutes controller-active and 15 minutes idle in the nominal model. Controller-active time is not equivalent to exclusive live gameplay. The sampled gameplay estimate for Thwaite was 24:02, including 5:37 two-player operation.

| Candidate | Longest completed genuine polling gap (ms) | Longest observed no-read interval (ms) | Nominal expirations | Disposition |
|---|---:|---:|---:|---|
| Thwaite | 66.104 | 116.793 | 0 | PASS, recommended |
| Spelunker USA | 1131.847 | 1131.847 | 0 | Nominal PASS, reserve (~68 ms margin) |
| Spelunker Japan | 1131.848 | 1131.848 | 0 | Nominal PASS, reserve (~68 ms margin) |
| Spy vs. Spy USA | 1049.553 | 1200 (censored) | 5 | FAIL, excluded |

Thwaite passed all reduced watchdog tests at 750, 1000, 1100 and 1150 ms. Both Spelunker revisions failed at or below 1100 ms and passed the matched 1150 ms test. Neither revision provides a meaningful advantage. Spy vs. Spy expired once at match end and four times idle on the nominal run; narrower reduced diagnostics do not establish a universally safe timeout. Its completed polling gap alone would conceal the actual failure. The Japanese Spy vs. Spy variant also differs in mapper. Retain nominal watchdog with no added circuitry.

## Recommended candidate pool

30 previously clean titles retained, 10 additions and Thwaite endurance qualification give **41 selectable candidates**, with Spelunker nominally clean but held as a reserve, and Spy vs. Spy rejected. Five disjoint eight-title sets (40 titles) plus one language-dependent alternate (Popeye no Eigo Asobi). This is theoretical capacity, not evidence of forty-game or five-pack hardware testing. The [candidate catalog and preset design](../../scripts/catalog/README.md) record the exact preferred source hashes, theme, genre, era, qualification, and proposed primary, mixed, Greatest Hits and personal configurations. The 41-title CSV is separate from the comprehensive survey tables.

The nine titles with earlier or current longer endurance evidence are distinguished from shorter gameplay-qualified passes. Lode Runner's observed earlier 748.622 ms gap is retained despite a smaller later measurement. No packs generated and no new builder implemented. The future selection engine is a documented backlog item.

## Preserved evidence

The original reports, source files, illustrated evidence, test scripts/logs, screenshots and checksum manifests remain in their original research archive folders. SQ04 independently verified 23 delivered files, with 7,127 internal evidence files. SQ04B independently verified all 28 delivered files. These are the reported archive-verification results, not a rerun of the emulator or verification of physical hardware.

Repository copies of workbook tables are metadata-only; original workbook sheet rows/labels and measurements are retained, omitting private Drive identifiers and the auxiliary additional-source field. Exact archive names and public checksums for the original deliverables are preserved in the phase manifests, which exclude the manifests themselves and upload-verification CSVs.

| Dataset | Record |
|---|---|
| Final per-title outcomes (169) | [sq04b-titles.csv](research-data/sq04b-titles.csv) |
| Final per-variant outcomes (267) | [sq04b-variants.csv](research-data/sq04b-variants.csv) |
| Priority endurance runs (4) | [sq04b-priority.csv](research-data/sq04b-priority.csv) |
| Conditional/reserve list | [sq04b-reserve.csv](research-data/sq04b-reserve.csv) |
| Variant classification deltas | [sq04b-delta.csv](research-data/sq04b-delta.csv) |
| New short VS test cases (78) | [sq04b-test-cases.csv](research-data/sq04b-test-cases.csv) |
| Source integrity records | [sq04b-source-integrity.csv](research-data/sq04b-source-integrity.csv) |
| Original SQ04 evidence deliverables | [sq04-evidence-sha256.txt](research-data/sq04-evidence-sha256.txt) |
| Original SQ04B evidence deliverables | [sq04b-evidence-sha256.txt](research-data/sq04b-evidence-sha256.txt) |

The preserved originals include `Side_Quest_04_Complete_Evidence.zip`, `Side_Quest_04_Engineering_Report.pdf`, `Side_Quest_04_Compatibility_Matrix.xlsx`, `SQ04B_Shakedown_Evidence.zip`, three priority evidence ZIPs, `Side_Quest_04B_Engineering_Report.pdf`, and `Side_Quest_04B_Compatibility_Matrix.xlsx`. The CSV extracts are not byte-identical replacements for those original files.

## Next milestone

Pause ROM research and resume P0 no-cut P1 harness construction during the next shop session. Physical NES expansion validation is out of scope until future hardware acquisition; no programming or new pack images in this milestone.
