# Validated NES candidate catalog and pack planning

Status: 2027-01-02. **Data and design only.** These titles passed the stated emulation compatibility criteria, not a physical UniSystem test. This catalog is separate from the existing four-bank P0 VS ROM builder.

- [Sortable candidate catalog](validated-titles.csv): 41 distinct titles, 40 primary and one alternate. Open in a spreadsheet or import as UTF-8 CSV.
- [Presets](presets.json): ordered, proposed bank assignments, alternative choices and one empty future custom configuration.
- [Compatibility profile](compatibility-profiles.json): common modeled hardware assumptions.
- [Survey results and evidence](../../docs/hardware/side-quest-04-nes-compatibility.md): includes rejected/conditional variants, not silently discarded.

## Catalog conventions

Each row points to one exact preferred source variant, identified by the full SHA-256 of the original NES file and a second hash of its PRG+CHR payload. The source archive/member names are historical inventory labels, not acquisition links. Region, revision, header-derived mapper and sizes, mirroring and timing are copied from the final survey. Do not select a different revision merely because its title matches.

The theme and genre are editorial navigation fields. Release era is approximate (NES/Famicom title era rather than arcade debut or exact archival revision year); precise year/publisher/developer are optional future metadata and not asserted here. Ms. Pac-Man is a 1990s NES release, Thwaite a 2010s homebrew, Virus the 1989 prototype, and Super Tetris II's exact era is not established. The survey's release-type labels are deliberately preserved, including its unofficial labels on the supplied Chack'n Pop and Super Tetris II variants; these labels are not a definitive publication history. Region does not establish language support. No known language barrier does not mean an exhaustive language audit. Popeye no Eigo Asobi is held as the alternate because its Japanese-language clues affect modes A/C, although mode B is an English-letter exercise.

`availability_at_validation` records a verified local source at survey time, not current commercial availability or redistribution permission. `validation_level` distinguishes an observed emulated gameplay pass from longer endurance evidence; `hardware_status` is independently tracked and currently not_tested for every title. In particular, ordinary control inputs do not prove every mechanic or distinct second-player behavior. The prior SQ03B and current SQ04B completed genuine $4017 polling gaps are kept separately; worst known completed gap is their maximum, not a guaranteed electrical bound. An observed no-read interval (including censoring) is a separate statistic; Thwaite's 116.793089 ms interval leaves 1083.206911 ms against the nominal 1200 ms timer. Blank values mean no corresponding measurement, not zero. For Lode Runner preserve the longer SQ03B gap of 748.622 ms.

## Primary thematic organization

Five disjoint eight-title sets are the default proposed organization. Bank numbers are logical selection positions, not wiring assignments.

| Set | Bank 0 | Bank 1 | Bank 2 | Bank 3 | Bank 4 | Bank 5 | Bank 6 | Bank 7 |
|---|---|---|---|---|---|---|---|---|
| Nintendo and early arcade classics | Donkey Kong | Donkey Kong Jr. | Donkey Kong 3 | Mario Bros. | Popeye | Kung Fu | Wrecking Crew | Donkey Kong Jr. Math |
| Maze and puzzle action | Pac-Man | Ms. Pac-Man | Dig Dug II - Trouble in Paradise | Mappy | Bomberman | Lode Runner | Nuts & Milk | Chack'n Pop |
| Shooters and space action | Space Invaders | Millipede | Xevious | Defender II | Star Force | Geimos | Volguard II | Warpman |
| Sports, fighting and racing | Baseball | Ice Hockey | 10-Yard Fight | Volleyball | M.U.S.C.L.E. - Tag Team Match | Urban Champion | Road Fighter | Antarctic Adventure |
| Adventure and curiosities | Elevator Action | Circus Charlie | Pac-Land | SonSon | The Tower of Druaga | Super Tetris II | Virus | Thwaite |

## Alternative mixed organization

The same 40 titles, each used exactly once, rearranged for variety. These are alternatives to, not additional unique titles beyond, the primary sets.

| Set | Bank 0 | Bank 1 | Bank 2 | Bank 3 | Bank 4 | Bank 5 | Bank 6 | Bank 7 |
|---|---|---|---|---|---|---|---|---|
| Variety 1 | Donkey Kong | Mappy | Space Invaders | Baseball | Kung Fu | Lode Runner | Circus Charlie | Virus |
| Variety 2 | Mario Bros. | Pac-Man | Xevious | Ice Hockey | Elevator Action | Nuts & Milk | Road Fighter | Geimos |
| Variety 3 | Donkey Kong Jr. | Ms. Pac-Man | Millipede | Volleyball | Pac-Land | Wrecking Crew | Star Force | Antarctic Adventure |
| Variety 4 | Popeye | Dig Dug II - Trouble in Paradise | Defender II | M.U.S.C.L.E. - Tag Team Match | SonSon | Chack'n Pop | Volguard II | Super Tetris II |
| Variety 5 | Donkey Kong 3 | Bomberman | Warpman | 10-Yard Fight | Urban Champion | The Tower of Druaga | Donkey Kong Jr. Math | Thwaite |

## Personal and Greatest Hits selections

| Logical bank | Personal picks | Greatest Hits |
|---|---|---|
| 0 | Donkey Kong **or** Donkey Kong Jr. | Donkey Kong |
| 1 | Bomberman | Mario Bros. |
| 2 | Space Invaders | Pac-Man |
| 3 | Lode Runner | Space Invaders |
| 4 | Virus | Elevator Action |
| 5 | Dig Dug II | Bomberman |
| 6 | Millipede | Kung Fu |
| 7 | Pac-Man **or** Ms. Pac-Man | Ice Hockey |

Personal choices intentionally remain unresolved; they yield four possible eight-title mixes. Popeye no Eigo Asobi is the single alternate, not a ninth bank or an unqualified default. Spelunker is a conditional reserve outside this selectable catalog; Spy vs. Spy is excluded. No packs have been assembled or tested as a complete eight-game combination from this dataset.

## Future menu-driven selection/build engine (design backlog)

Do not implement yet. Treat the CSV and JSON files as input data, not executable build instructions or a menu running on the arcade PCB. The future host-side tool should:

1. Load a versioned profile, candidate catalog and presets; list and filter by theme, genre, approximate era, language accessibility, survey release type, region/revision, source availability, emulation qualification, worst measured watchdog gap and hardware status.
2. Scan a user-supplied local directory to match exact preferred whole-file and payload SHA-256 values; show missing, duplicate and unvalidated variants, with no fetching. Keep availability distinct from qualification and preserve the source archives.
3. Offer primary, variety, Greatest Hits, personal and custom selection; let the operator pin titles and rank manual priorities (and explicitly resolve alternatives), select/reorder eight unique titles, and show the final bank order. Respect manual choices over automatic recommendations; no silent substitutes, no reserve/borderline promotion and no incompatible profile mixing. An alternate is opt-in. Treat unknowns and untested variants as unavailable by default.
4. Validate all eight selected sources against the common profile and exact source hashes; refuse unsupported mappers, CHR RAM, nonconforming sizes, headers/trainers or mismatched payloads; do not patch source material. Before any build, present a dry-run manifest including IDs, source hashes, revision, hardware assumptions, validation levels, bank order and any qualification warnings. Require explicit confirmation to generate output.
5. In a future separately approved build phase, generate deterministic images from privately supplied verified source data with per-bank and full-image SHA-256 checks, an independent reconstruction/readback check, and explicit physical programming/readback instructions. Validate failures with synthetic fixtures, including wrong hashes, wrong lengths, duplicate bank choices, swapped banks and deliberate corruption. Keep emulation and physical status separate; future bench validation should add evidence and status without erasing original survey results.
6. Preserve the current P0 workflow, scripts and existing output as-is; add a new profile-specific workflow rather than changing behavior of existing commands. Version schemas; retain past results and preset revisions with dates. Do not claim an electrical mechanism has been validated by a host-side build.

Future implementation and hardware acquisition are deferred. Neither this data-only catalog nor the presets invoke the existing builder.
