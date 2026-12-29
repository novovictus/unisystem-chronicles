# UniSystem Chronicles: side-side quests

Recorded December 28, 2026. Deferred exploratory backlog for the Arcade project, intentionally separate from the main restoration roadmap. Revisit only if P0 succeeds, the original Nintendo hardware is stable, and the research remains interesting. None of these items is a requirement or a commitment to build.

## A. Native NES / PlayChoice-10 software on the VS motherboard

Explore running compatible NES/Famicom or PlayChoice-10 game software on the original MDS-01-CPU without emulating the CPU or PPU. For PC10, evaluate game PRG/CHR rather than its instruction ROM or Z80 supervision. The initial six-socket layout can expose 32 KiB PRG plus 16 KiB CHR (8 KiB at a time); four aligned static banks in six 27C256 EPROMs offer 192 KiB total physical capacity per side, not 192 KiB simultaneously addressable. NROM is the first target; mapper-dependent games need compatible hardware or a separately engineered mapper. Screen mirroring, palette, controls, watchdog, coin handling and exact chip-select behavior may require game-specific adaptation.

Potential test targets: authorized NES software using the owner's own media; Donkey Kong Jr. is thematically interesting given the cabinet's provenance, while Kung Fu, Mario Bros., Bomberman and BurgerTime have prior community compatibility reports. Reports are not validation on the cabinet's RP2C04-0004. A developer-released homebrew candidate, VS. From Below, supports that PPU and the UniSystem, with source and prepared EPROM images available. It would be a sensible control before experimenting with new conversions.

References for future recall:
- Dan Van Derveer, NESToVSRoms (2015): https://github.com/cyberkni/NESToVSRoms
- Compatibility list (primarily MAME testing, not blanket physical proof): https://github.com/cyberkni/NESToVSRoms/wiki/Game-Compatibility-List
- KLOV experiments, 2015 onward: https://forums.arcade-museum.com/threads/nes-games-on-nintendo-uni-dualsystem-boards.335031/
- Shawn Crawford, NES Mapper Reader (.NET 3.5): https://github.com/sleepy9090/nesmapperprogram
- Matt Hughson, VS. From Below: https://mhughson.itch.io/from-below
- Porting guide: https://www.matthughson.com/2021/02/18/converting-an-nes-game-to-a-vs-system-game/
- NESdev: https://www.nesdev.org/wiki/Vs._System and https://www.nesdev.org/wiki/INES_Mapper_099

## B. Physical-cartridge-to-native-VS boot loader

Speculative engineering direction: insert a supported physical NES cartridge, read it on boot or when the cartridge changes, identify the mapper and image by checksums, validate against a local compatibility profile, and prepare PRG/CHR images for the native Nintendo VS hardware. The SBC handles high-level I/O and conversion, not gameplay or real-time ROM bus responses. A deterministic microcontroller/FPGA or SRAM-backed programmable ROM interface serves the original CPU and PPU. The UV EPROMs planned for P0 cannot be updated electronically in circuit.

Proposed flow: cartridge connector -> read-only cartridge reader -> SBC identification/verification/conversion -> electrically programmable ROM socket modules -> original VS hardware. Hold the target in a verified safe reset or isolate it while loading and checking the complete image set; prevent bus contention and backfeeding, use appropriate voltage interfaces, and do not release until the data is stable. Unknown or unsupported cartridges fail closed. A validated known-good fallback set would remain available. Do not assume all mapper types are supported or that conversion is universal. Cartridge change detection and optional verified caching are future considerations.

Leverage existing hardware and open-source references rather than design each subsystem from scratch:
- Owner's existing OSCR and upstream Arduino-based source: https://github.com/sanni/cartreader
- PicoROM, RP2040 DIP-28/DIP-32 programmable ROM emulator with USB and reset control: https://github.com/wickerwaka/PicoROM
- One ROM, open-source RP2350 configurable ROM replacement supporting 2764/27C256: https://github.com/piersfinlayson/one-rom
- SRAM-based EPROM emulator for Arduino Mega: https://www.ythiee.com/2023/01/02/eprom-emulator-shield-for-arduino-mega-2560/
- Multi-EPROM SRAM emulator: https://github.com/terra343/eprom-emulator-ESP
- Earlier UniVersus FPGA/CPLD flash-cart project (2015; release status not established): https://forums.arcade-museum.com/threads/universus-nintendo-vs-flash-cart.355106/

Initial future experiment would use one supported game and one half of the motherboard. Validate a single ROM emulator on a safe test fixture, then coordinated loading of PRG and CHR modules. A Pi/Arduino/MCU split is a candidate rather than a prescribed BOM. Avoid live swapping or powered ROM output contention until a reliable reset/control and isolation scheme is proven.

## C. Software-controlled mapper / development platform

A separate, more ambitious branch: using a latch or programmable logic to observe appropriate CPU accesses and drive additional address inputs dynamically, supporting more than static game selection. A custom mapper must account for actual CPU/PPU address windows, fixed reset vectors, mapper register writes and CHR ROM/RAM behavior. Larger EPROMs alone do not implement this. An optional future development board with independently loadable PRG and CHR would be useful for authorized homebrew and diagnostics, while retaining the original CPU/PPU and leaving the other motherboard half in conventional EPROM operation.

## Decision gate

P0 first: verify programmable replacement EPROMs, validate power and original board operation, then demonstrate safe socket-level bank selection. Do not buy additional hardware or extend project scope solely for these side-side quests until the baseline succeeds and the owner elects to revisit them.
