#requires -Version 7.0
<#
.SYNOPSIS
  Build or verify six 32 KiB EPROM images using local Nintendo VS. System dumps.
.DESCRIPTION
  Run from My Drive\Backup\Test (or pass -Root). The source ZIP archives and
  ../SMB4_BU remain unchanged. No downloads, ROM patching, extraction to disk,
  programmer control, or hardware changes are performed.
  Source identity and socket mapping: current MAME vsnes.cpp ROM definitions,
  https://github.com/mamedev/mame/blob/master/src/mame/nintendo/vsnes.cpp
  Original SMB SHA-256 values: ../SMB4_BU/SHA256-manifest.csv (renamed files).
  Archive inventory: My Drive/Backup/Test, 2026-12-30.
  The canonical suprmrio.zip is a verified copy of the original cabinet dump.
  All 53 ZIP titles are catalogued; special hardware sets are intentionally blocked.
  PowerShell 7+ required. Run -Mode SelfTest first for a synthetic, read-only test.
.EXAMPLE
  pwsh -NoProfile -File .\Build-UniSystemROMs.ps1
.EXAMPLE
  pwsh -NoProfile -File .\Build-UniSystemROMs.ps1 -Mode Verify -RunDirectory .\EPROM_Builds\<run> -DumpDirectory .\Dumps
.EXAMPLE
  pwsh -NoProfile -File .\Build-UniSystemROMs.ps1 -Mode Catalog
.EXAMPLE
  pwsh -NoProfile -File .\Build-UniSystemROMs.ps1 -Mode SelfTest
#>
[CmdletBinding()]
param(
    [ValidateSet('Build','Verify','Catalog','SelfTest')][string]$Mode = 'Build',
    [string]$Root = (Get-Location).Path,
    [string]$RunDirectory,
    [string]$DumpDirectory,
    [switch]$AllowPartial
)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$FormatVersion = 1
$Sockets = @('6A','6B','6C','6D','8A','8B')
$ToMain = @{ '6A'='1A'; '6B'='1B'; '6C'='1C'; '6D'='1D'; '8A'='2A'; '8B'='2B' }
$PPUs = @('RP2C04-0004','RP2C04-0001','RP2C04-0002','RP2C04-0003','2C03-Family','RC2C05-01','RC2C05-02','RC2C05-03','RC2C05-04')
$BankSize = 8192
$ImageSize = 32768
# Static inventory and reference hashes, not ROM contents. Local files only.
$CatalogJson = @'
[
{"Set":"SMB4_BU","Title":"Vs. Super Mario Bros. (your verified original dump)","PPU":"RP2C04-0004","CompatiblePPUs":["RP2C04-0004"],"Category":"6ROMs","Path":"../SMB4_BU","Supported":true,"Note":"Source: original backup. Verify SHA-256 against the preserved manifest values (renamed files).","Parts":[{"Socket":"6D","Name":"MDS-SM4-1Dor6D.bin","SHA256":"DCAB9A3C79FF99CD3366C85596A3677D346D65B859C77E89056EF9A62388ADBE","SHA1":"08162A7C987F1939D09BEBDB676F596C86ABF465","CRC32":"BE4D5436"},{"Socket":"6C","Name":"MDS-SM4-1Cor6C.bin","SHA256":"615C7B270BCE31759B7AEEB966A4F0AFCCD04F76BA654D6F4F5FA05F92547386","SHA1":"DE4494E4DD52F7F7B04CF1D9019FD89FB90EACA9","CRC32":"5E3FB550"},{"Socket":"6B","Name":"MDS-SM4-1Bor6B.bin","SHA256":"E65BAB1EB2D0747ACBFE1B51BE3E27FF5CD2893AD9E6F902FD37ACED7BA86894","SHA1":"8563CEACA664CF4495EF1020C07179CA7E4AF9F3","CRC32":"B1B87893"},{"Socket":"6A","Name":"MDS-SM4-1Aor6A.bin","SHA256":"FF0E6090DDC0D10BCE56A2CE8D6710D03A9015F535A76C9EE5341EDE800B062B","SHA1":"F17DB88CE0C9BF1ED88DC16B9650F11D10835CEC","CRC32":"1ABF053C"},{"Socket":"8B","Name":"MDS-SM4-2Bor8B.bin","SHA256":"BD5E7F307E1C3C3458B9CDFB3DB7DEB751F238079EE0DB78ED75C20D60FF081D","SHA1":"22AB61589742CFA4CC6856F7205D7B4B8310BC4D","CRC32":"42418D40"},{"Socket":"8A","Name":"MDS-SM4-2Aor8A.bin","SHA256":"B26EA7836D3BB370A9D4551471C096671AC074C7329B29076CEC5AB366303CC0","SHA1":"69ECF7A3CC8BF719C1581EC7C0D68798817D416F","CRC32":"15506B86"}]},
{"Set":"suprmrio","Title":"Vs. Super Mario Bros. (Set E Rev 4; verified original dump copy)","PPU":"RP2C04-0004","CompatiblePPUs":["RP2C04-0004"],"Category":"6ROMs","Path":"RP2C04-0004/6ROMs/suprmrio.zip","Supported":true,"Note":"Verified byte-for-byte against SMB4_BU and MAME SHA-1. Canonical MAME member names.","Parts":[{"Socket":"6D","Name":"mds-sm4-4__1dor6d_e.1d or 6d","SHA256":"DCAB9A3C79FF99CD3366C85596A3677D346D65B859C77E89056EF9A62388ADBE","SHA1":"08162A7C987F1939D09BEBDB676F596C86ABF465","CRC32":"BE4D5436"},{"Socket":"6C","Name":"mds-sm4-4__1cor6c_e.1c or 6c","SHA256":"615C7B270BCE31759B7AEEB966A4F0AFCCD04F76BA654D6F4F5FA05F92547386","SHA1":"DE4494E4DD52F7F7B04CF1D9019FD89FB90EACA9","CRC32":"5E3FB550"},{"Socket":"6B","Name":"mds-sm4-4__1bor6b_e.1b or 6b","SHA256":"E65BAB1EB2D0747ACBFE1B51BE3E27FF5CD2893AD9E6F902FD37ACED7BA86894","SHA1":"8563CEACA664CF4495EF1020C07179CA7E4AF9F3","CRC32":"B1B87893"},{"Socket":"6A","Name":"mds-sm4-4__1aor6a_e.1a or 6a","SHA256":"FF0E6090DDC0D10BCE56A2CE8D6710D03A9015F535A76C9EE5341EDE800B062B","SHA1":"F17DB88CE0C9BF1ED88DC16B9650F11D10835CEC","CRC32":"1ABF053C"},{"Socket":"8B","Name":"mds-sm4-4__2bor8b_e.2b or 8b","SHA256":"BD5E7F307E1C3C3458B9CDFB3DB7DEB751F238079EE0DB78ED75C20D60FF081D","SHA1":"22AB61589742CFA4CC6856F7205D7B4B8310BC4D","CRC32":"42418D40"},{"Socket":"8A","Name":"mds-sm4-4__2aor8a_e.2a or 8a","SHA256":"B26EA7836D3BB370A9D4551471C096671AC074C7329B29076CEC5AB366303CC0","SHA1":"69ECF7A3CC8BF719C1581EC7C0D68798817D416F","CRC32":"15506B86"}]},
{"Set":"jajamaru","Title":"Vs. Ninja Jajamaru Kun (Japan)","PPU":"RC2C05-01","CompatiblePPUs":["RC2C05-01"],"Category":"6ROMs","Path":"RC2C05-01/6ROMs/jajamaru.zip","Supported":true,"Note":"Native six-ROM layout.","Parts":[{"Socket":"6D","Name":"10.bin","SHA1":"EBCF9AD06E302C51EE4432631A6B0FB85A9630ED","CRC32":"16AF1704"},{"Socket":"6C","Name":"9.bin","SHA1":"6A0C9CF97006A8A41DC2F025A5F8ACBB798DEC60","CRC32":"DB7D1814"},{"Socket":"6B","Name":"8.bin","SHA1":"1E5E2A9E0DCEBECCD7DF59491CA0BC5AC4D0D42B","CRC32":"CE263271"},{"Socket":"6A","Name":"7.bin","SHA1":"1F67B58BACB145A3FF8B8380B44CD60251051C71","CRC32":"A406D0E4"},{"Socket":"8B","Name":"12.bin","SHA1":"8CB4B0819652DF484553B9DD1F82391D51C90FCC","CRC32":"C91D536A"},{"Socket":"8A","Name":"11.bin","SHA1":"402DCF6AD443BAEEE3038ECAB12DB008A1AD2787","CRC32":"F0034C04"}]},
{"Set":"topgun","Title":"Vs. Top Gun","PPU":"RC2C05-04","CompatiblePPUs":["RC2C05-04"],"Category":"Daughterboard-Mapper","Path":"RC2C05-04/Daughterboard-Mapper/topgun.zip","Supported":false,"Note":"Requires special hardware or a different ROM layout; not supported by this six-socket builder.","Parts":[]},
{"Set":"nvs_mightybj","Title":"Vs. Mighty Bomb Jack (Japan)","PPU":"RC2C05-02","CompatiblePPUs":["RC2C05-02"],"Category":"5ROMs","Path":"RC2C05-02/5ROMs/nvs_mightybj.zip","Supported":true,"Note":"EXPERIMENTAL: absent socket(s) are filled with FF; this is not electrically equivalent to an empty socket.","Parts":[{"Socket":"6D","Name":"1d.bin","SHA1":"EAFB8636D994A10CAEE9EB0BA544260281706058","CRC32":"55DC8D77"},{"Socket":"6C","Name":"1c.bin","SHA1":"2652AEF97AAE122711EF471D9DC1D42F6393B91F","CRC32":"151A6D15"},{"Socket":"6B","Name":"1b.bin","SHA1":"58B1ACA3E0CD32769978C704177D6DDEB70AC95A","CRC32":"9F9944BC"},{"Socket":"6A","Name":"1a.bin","SHA1":"C50FD29EA91BBA3D59E943496D0941FE0E4EFCB2","CRC32":"76F49B65"},{"Socket":"8B","Name":"2b.bin","SHA1":"09EB9D93B680C9EEFDE5EE6E16CF81DE931CCCB9","CRC32":"5425A4D0"}]},
{"Set":"vsgshoe","Title":"Vs. Gumshoe (set GM5)","PPU":"RC2C05-03","CompatiblePPUs":["RC2C05-03"],"Category":"LightGun-Mapper","Path":"RC2C05-03/LightGun-Mapper/vsgshoe.zip","Supported":false,"Note":"Requires special hardware or a different ROM layout; not supported by this six-socket builder.","Parts":[]},
{"Set":"smgolfj","Title":"Vs. Stroke & Match Golf (Men Version) (Japan, set GF3 B)","PPU":"2C03-Family","CompatiblePPUs":["2C03-Family"],"Category":"6ROMs","Path":"2C03-Family/6ROMs/smgolfj.zip","Supported":true,"Note":"Native six-ROM layout.","Parts":[{"Socket":"6D","Name":"mds-gf3 b.6d","SHA1":"F787F5EBE584CC95428B63660CD41E2B3DF6DDF2","CRC32":"8CE375B6"},{"Socket":"6C","Name":"mds-gf3 b.6c","SHA1":"5F5C5E50024FE113240F1B0B3B6D38CBF9130133","CRC32":"50A938D3"},{"Socket":"6B","Name":"mds-gf3 b.6b","SHA1":"12FF2F0EC7418754F9B6E600746E15F345E3DDAA","CRC32":"7DC39F1F"},{"Socket":"6A","Name":"mds-gf3 b.6a","SHA1":"008AB9098F9CE564BCB4BEB17285C2BC18B529FF","CRC32":"9B8A2106"},{"Socket":"8B","Name":"mds-gf3 b.8b","SHA1":"A639E463FD0ABFB1BFF0DD17AA0C9F70A72EE139","CRC32":"7EF68029"},{"Socket":"8A","Name":"mds-gf3 b.8a","SHA1":"E0D34161A1879975F51C12222CF366228170B0E3","CRC32":"F2285878"}]},
{"Set":"vspinbalj","Title":"Vs. Pinball (Japan, set PN3 B)","PPU":"2C03-Family","CompatiblePPUs":["2C03-Family"],"Category":"6ROMs","Path":"2C03-Family/6ROMs/vspinbalj.zip","Supported":true,"Note":"Native six-ROM layout.","Parts":[{"Socket":"6D","Name":"mds-pn3 b.6d","SHA1":"4A3EA9E85B60CAF8B6975FD2798BC59E86EC257F","CRC32":"FD50C42E"},{"Socket":"6C","Name":"mds-pn3 b.6c","SHA1":"682B31DFBDF1EE44FD5D5D63169AB35409E93546","CRC32":"59BEB9E5"},{"Socket":"6B","Name":"mds-pn3 b.6b","SHA1":"C548C1B94D3807B4968629C7FDCE8AAE3A61E6E0","CRC32":"CE7F47CE"},{"Socket":"6A","Name":"mds-pn3 b.6a","SHA1":"A38FBF25C93DFC73658D3837B2B6397736E8D2F2","CRC32":"5685E2EE"},{"Socket":"8B","Name":"mds-pn3 b.8b","SHA1":"AEF18CEE358AF202EC48C1C36986E42E134466B1","CRC32":"1E3FEC3E"},{"Socket":"8A","Name":"mds-pn3 b.8a","SHA1":"AF69564B51AA42EF0815C952E0D0D0D928651685","CRC32":"6F963A65"}]},
{"Set":"starlstr","Title":"Vs. Star Luster","PPU":"2C03-Family","CompatiblePPUs":["2C03-Family","RP2C04-0001","RP2C04-0002","RP2C04-0003","RP2C04-0004"],"Category":"6ROMs","Path":"2C03-Family/6ROMs/starlstr.zip","Supported":true,"Note":"Native six-ROM layout. MAME documents alternate PPU support via DIP switches; set the title-specific DIP settings.","Parts":[{"Socket":"6D","Name":"sl_04.1d","SHA1":"A4CFDB9D74538A162825D9FBBED67E2A645BCC2C","CRC32":"4FD5B385"},{"Socket":"6C","Name":"sl_03.1c","SHA1":"F6FD5A6028B111A8FCA68684BAD651A92E0FD7BE","CRC32":"F26CD7CA"},{"Socket":"6B","Name":"sl_02.1b","SHA1":"4438D13DAD793BBC158A5D163CCD4AE26F914FB5","CRC32":"9308F34E"},{"Socket":"6A","Name":"sl_01.1a","SHA1":"A1220313F4C6EE1EE0BEEE9792F2E9038EAA4CB3","CRC32":"D87296E4"},{"Socket":"8B","Name":"sl_06.2b","SHA1":"4FCBE4BB959689948CB8F505D5C495DABB893F7B","CRC32":"25F0E027"},{"Socket":"8A","Name":"sl_05.2a","SHA1":"53C3588BD25BAA6B8FF41F4755DB9E0E806C9719","CRC32":"2BBB45FD"}]},
{"Set":"vsmahjng","Title":"Vs. Mahjong (Japan)","PPU":"2C03-Family","CompatiblePPUs":["2C03-Family"],"Category":"DualSystem","Path":"2C03-Family/DualSystem/vsmahjng.zip","Supported":false,"Note":"Requires special hardware or a different ROM layout; not supported by this six-socket builder.","Parts":[]},
{"Set":"vstennisb","Title":"Vs. Tennis (Japan/USA, set 3)","PPU":"2C03-Family","CompatiblePPUs":["2C03-Family"],"Category":"DualSystem","Path":"2C03-Family/DualSystem/vstennisb.zip","Supported":false,"Note":"Requires special hardware or a different ROM layout; not supported by this six-socket builder.","Parts":[]},
{"Set":"vstennisa","Title":"Vs. Tennis (Japan/USA, set 2)","PPU":"2C03-Family","CompatiblePPUs":["2C03-Family"],"Category":"DualSystem","Path":"2C03-Family/DualSystem/vstennisa.zip","Supported":false,"Note":"Requires special hardware or a different ROM layout; not supported by this six-socket builder.","Parts":[]},
{"Set":"vstennis","Title":"Vs. Tennis (Japan/USA, set TE A-3)","PPU":"2C03-Family","CompatiblePPUs":["2C03-Family"],"Category":"DualSystem","Path":"2C03-Family/DualSystem/vstennis.zip","Supported":false,"Note":"Requires special hardware or a different ROM layout; not supported by this six-socket builder.","Parts":[]},
{"Set":"duckhunt","Title":"Vs. Duck Hunt (set DH3 E)","PPU":"2C03-Family","CompatiblePPUs":["2C03-Family"],"Category":"LightGun","Path":"2C03-Family/LightGun/duckhunt.zip","Supported":false,"Note":"Requires special hardware or a different ROM layout; not supported by this six-socket builder.","Parts":[]},
{"Set":"bnglngby","Title":"Vs. Raid on Bungeling Bay (RD4-2 B)","PPU":"RP2C04-0002","CompatiblePPUs":["RP2C04-0002"],"Category":"7ROMs-Special","Path":"RP2C04-0002/7ROMs-Special/bnglngby.zip","Supported":false,"Note":"Requires special hardware or a different ROM layout; not supported by this six-socket builder.","Parts":[]},
{"Set":"cstlevna","Title":"Vs. Castlevania","PPU":"RP2C04-0002","CompatiblePPUs":["RP2C04-0002"],"Category":"Daughterboard-Mapper","Path":"RP2C04-0002/Daughterboard-Mapper/cstlevna.zip","Supported":false,"Note":"Requires special hardware or a different ROM layout; not supported by this six-socket builder.","Parts":[]},
{"Set":"wrecking","Title":"Vs. Wrecking Crew","PPU":"RP2C04-0002","CompatiblePPUs":["RP2C04-0002"],"Category":"DualSystem","Path":"RP2C04-0002/DualSystem/wrecking.zip","Supported":false,"Note":"Requires special hardware or a different ROM layout; not supported by this six-socket builder.","Parts":[]},
{"Set":"vssoccer","Title":"Vs. Soccer (set SC4-2 A)","PPU":"RP2C04-0002","CompatiblePPUs":["RP2C04-0002"],"Category":"6ROMs","Path":"RP2C04-0002/6ROMs/vssoccer.zip","Supported":true,"Note":"Native six-ROM layout.","Parts":[{"Socket":"6D","Name":"mds-sc4-2 a.1d or 6d","SHA1":"1AC06ADE7412C476B834190034D94420863FE301","CRC32":"722FC5BC"},{"Socket":"6C","Name":"mds-sc4-2 a.1c or 6c","SHA1":"95E79633DFA4468E2A2AF6D0A2CF5A23E4F23EB1","CRC32":"6407CB08"},{"Socket":"6B","Name":"mds-sc4-2 a.1b or 6b","SHA1":"2B7916805A0F09C10A334BA3C13481CE1DA82BE1","CRC32":"D156B824"},{"Socket":"6A","Name":"mds-sc4-2 a.1a or 6a","SHA1":"9509BD984CA1CA6FCE83874A6E13E75CDF91726B","CRC32":"2D75CA32"},{"Socket":"8B","Name":"mds-sc4-2 a.2b or 8b","SHA1":"B35EF4C2CF071DB77CEC1B4529B43A20CFCCE172","CRC32":"307B19AB"},{"Socket":"8A","Name":"mds-sc4-2 a.2a or 8a","SHA1":"AA5673B57833D1F32C2CB0230A809397EC6103B4","CRC32":"7263613A"}]},
{"Set":"ladygolfe","Title":"Vs. Stroke & Match Golf (Ladies Version, set LG4 E)","PPU":"RP2C04-0002","CompatiblePPUs":["RP2C04-0002"],"Category":"6ROMs","Path":"RP2C04-0002/6ROMs/ladygolfe.zip","Supported":true,"Note":"Native six-ROM layout.","Parts":[{"Socket":"6D","Name":"mds-lg4 e.1d or 6d","SHA1":"48CBCF9B87E522B20599BCF2B61DF81BFD55DB7B","CRC32":"408EA247"},{"Socket":"6C","Name":"mds-lg4 e.1c or 6c","SHA1":"8024A2A89573700250C1C12AB8F59F4848F87F78","CRC32":"75214CF3"},{"Socket":"6B","Name":"mds-lg4 e.1b or 6b","SHA1":"891C2BC2B6E1EE1D58BAEA22714133CAE6E38B8D","CRC32":"67F40126"},{"Socket":"6A","Name":"mds-lg4 e.1a or 6a","SHA1":"5C36DCB115D4233A1E03FAA28E95D2662953CA91","CRC32":"44393845"},{"Socket":"8B","Name":"mds-lg4 e.2b or 8b","SHA1":"E8F09BFFA3FA1A1CAC8FA25DF9FBA962951C1FB3","CRC32":"95618947"},{"Socket":"8A","Name":"mds-lg4 e.2a or 8a","SHA1":"B998B46FE83E76FAC3D7B71495D1DA8580A731F9","CRC32":"D07407B1"}]},
{"Set":"ladygolf","Title":"Vs. Stroke & Match Golf (Ladies Version, set LG4 ?)","PPU":"RP2C04-0002","CompatiblePPUs":["RP2C04-0002"],"Category":"6ROMs","Path":"RP2C04-0002/6ROMs/ladygolf.zip","Supported":true,"Note":"Native six-ROM layout.","Parts":[{"Socket":"6D","Name":"lg-1d","SHA1":"145A75F30F1FAB5B1BABF01ADA9ED23F59C2C18D","CRC32":"8B2AB436"},{"Socket":"6C","Name":"lg-1c","SHA1":"C8322F07DF0ADBD70CB49F2284B046478A3A57C1","CRC32":"BDA6B432"},{"Socket":"6B","Name":"lg-1b","SHA1":"563028F8DB9AD221D8AC8F8096B4587B822EEDB7","CRC32":"DCDD8220"},{"Socket":"6A","Name":"lg-1a","SHA1":"00131637EB76154C4F04EB54707E0E7B453D4580","CRC32":"26A3CB3B"},{"Socket":"8B","Name":"mds-lg4 e.2b or 8b","SHA1":"E8F09BFFA3FA1A1CAC8FA25DF9FBA962951C1FB3","CRC32":"95618947"},{"Socket":"8A","Name":"mds-lg4 e.2a or 8a","SHA1":"B998B46FE83E76FAC3D7B71495D1DA8580A731F9","CRC32":"D07407B1"}]},
{"Set":"smgolfb","Title":"Vs. Stroke & Match Golf (Men Version, set GF4-2 ?)","PPU":"RP2C04-0002","CompatiblePPUs":["RP2C04-0002"],"Category":"6ROMs","Path":"RP2C04-0002/6ROMs/smgolfb.zip","Supported":true,"Note":"Native six-ROM layout.","Parts":[{"Socket":"6D","Name":"mds-gf4-2.1d","SHA1":"EE7539A46E0E062FFD63D84E8B83DE29B860A501","CRC32":"A3E286D3"},{"Socket":"6C","Name":"mds-gf4-2.1c","SHA1":"2EBCC548AC8DEFC521860D2D2F585BE0EEE6620E","CRC32":"E477E48B"},{"Socket":"6B","Name":"mds-gf4-2.1b","SHA1":"52AA7E798FF8D933B023BCADE81A39F7E27D02C5","CRC32":"7D80B511"},{"Socket":"6A","Name":"mds-gf4-2.1a","SHA1":"0F0F3A24B844265C304B10016F33E91B323A9A98","CRC32":"7B767DA6"},{"Socket":"8B","Name":"mds-gf4-2 f.2b or 8b","SHA1":"4E57AAB58FB250DA951A9AECD21D6AA79E697BCB","CRC32":"2782A3E5"},{"Socket":"8A","Name":"mds-gf4-2 f.2a or 8a","SHA1":"44F46421ADABBC40135C681592CB5226B7C9012A","CRC32":"6E93FDEF"}]},
{"Set":"smgolf","Title":"Vs. Stroke & Match Golf (Men Version, set GF4-2 F)","PPU":"RP2C04-0002","CompatiblePPUs":["RP2C04-0002"],"Category":"6ROMs","Path":"RP2C04-0002/6ROMs/smgolf.zip","Supported":true,"Note":"Native six-ROM layout.","Parts":[{"Socket":"6D","Name":"mds-gf4-2 f.1d or 6d","SHA1":"87DC063D295F55871598A1E1EB4E62CE298B2F0C","CRC32":"4A723087"},{"Socket":"6C","Name":"mds-gf4-2 f.1c or 6c","SHA1":"33B42EB5641EC947B2F2DCBC632EE6C81FA2FFE3","CRC32":"2DEBDA63"},{"Socket":"6B","Name":"mds-gf4-2 f.1b or 6b","SHA1":"7165EE59D3787CB56EED4791351DA07F4BCC68ED","CRC32":"6783652F"},{"Socket":"6A","Name":"mds-gf4-2 f.1a or 6a","SHA1":"9E3B46FE08BE893935138247ED3168D19D55312E","CRC32":"BFC17263"},{"Socket":"8B","Name":"mds-gf4-2 f.2b or 8b","SHA1":"4E57AAB58FB250DA951A9AECD21D6AA79E697BCB","CRC32":"2782A3E5"},{"Socket":"8A","Name":"mds-gf4-2 f.2a or 8a","SHA1":"44F46421ADABBC40135C681592CB5226B7C9012A","CRC32":"6E93FDEF"}]},
{"Set":"nvs_machrider","Title":"Vs. Mach Rider (Endurance Course Version)","PPU":"RP2C04-0002","CompatiblePPUs":["RP2C04-0002"],"Category":"6ROMs","Path":"RP2C04-0002/6ROMs/nvs_machrider.zip","Supported":true,"Note":"Native six-ROM layout.","Parts":[{"Socket":"6D","Name":"mr-1d","SHA1":"7B148BA7F7EEA64509733F94B4EAAFE5BFCF3527","CRC32":"379C44B9"},{"Socket":"6C","Name":"mr-1c","SHA1":"65F06A8EACA3347432F3F2F673A24692415D869F","CRC32":"CB864802"},{"Socket":"6B","Name":"mr-1b","SHA1":"AEDB7AB1EF0CD32F325EC9FC948CA1E21A78AA7A","CRC32":"5547261F"},{"Socket":"6A","Name":"mr-1a","SHA1":"C66807CA372D2E5AC11030FDF3D30E30617D4E72","CRC32":"E3E3900D"},{"Socket":"8B","Name":"mr-2b","SHA1":"671F37BCE742E63250296E62C143F8A82F860B04","CRC32":"33A2B41A"},{"Socket":"8A","Name":"mr-2a","SHA1":"02B6A9BC21367C481D0091FA8A8F2D1B841244BF","CRC32":"685899D8"}]},
{"Set":"vsslalom","Title":"Vs. Slalom","PPU":"RP2C04-0002","CompatiblePPUs":["RP2C04-0002"],"Category":"5ROMs-SpecialControls","Path":"RP2C04-0002/5ROMs-SpecialControls/vsslalom.zip","Supported":true,"Note":"EXPERIMENTAL: absent socket(s) are filled with FF; this is not electrically equivalent to an empty socket. Original file label is 2A (maps to 8A); physical CHR selection and special controls require validation.","Parts":[{"Socket":"6D","Name":"mds-sl4.1d","SHA1":"C9A3743A1CAAA417C3828365A4C7A75272C20146","CRC32":"6240A07D"},{"Socket":"6C","Name":"mds-sl4.1c","SHA1":"BA55258396A17858E136FE45332F6CC13A46B072","CRC32":"27C355E4"},{"Socket":"6B","Name":"mds-sl4.1b","SHA1":"5E7FCFA1999C52F94BE28C693ACFFC6E5D434674","CRC32":"D4825FBF"},{"Socket":"6A","Name":"mds-sl4.1a","SHA1":"FA85F8A481F3847B33FD9DF005DF4FDE59080BCE","CRC32":"82333F80"},{"Socket":"8A","Name":"mds-sl4.2a","SHA1":"9B12CD37246237C24A8077C6184A2F71D342AC47","CRC32":"977BB126"}]},
{"Set":"suprmrioa","Title":"Vs. Super Mario Bros. (set ?, harder)","PPU":"RP2C04-0004","CompatiblePPUs":["RP2C04-0004"],"Category":"6ROMs","Path":"RP2C04-0004/6ROMs/suprmrioa.zip","Supported":true,"Note":"Native six-ROM layout. Harder variant, NOT your original SMB dump.","Parts":[{"Socket":"6D","Name":"mds-sm4-4__1dor6d_e.1d or 6d","SHA1":"08162A7C987F1939D09BEBDB676F596C86ABF465","CRC32":"BE4D5436"},{"Socket":"6C","Name":"__suprmrioa,.1c or 6c","SHA1":"5C2C49938A12AFFC03E64E5BDAB307998BE20020","CRC32":"0011FC5A"},{"Socket":"6B","Name":"mds-sm4-4__1bor6b_e.1b or 6b","SHA1":"8563CEACA664CF4495EF1020C07179CA7E4AF9F3","CRC32":"B1B87893"},{"Socket":"6A","Name":"mds-sm4-4__1aor6a_e.1a or 6a","SHA1":"F17DB88CE0C9BF1ED88DC16B9650F11D10835CEC","CRC32":"1ABF053C"},{"Socket":"8B","Name":"mds-sm4-4__2bor8b_e.2b or 8b","SHA1":"22AB61589742CFA4CC6856F7205D7B4B8310BC4D","CRC32":"42418D40"},{"Socket":"8A","Name":"mds-sm4-4__2aor8a_e.2a or 8a","SHA1":"69ECF7A3CC8BF719C1581EC7C0D68798817D416F","CRC32":"15506B86"}]},
{"Set":"skatekds","Title":"Vs. Skate Kids. (Graphic hack of Super Mario Bros.)","PPU":"RP2C04-0004","CompatiblePPUs":["RP2C04-0004"],"Category":"6ROMs","Path":"RP2C04-0004/6ROMs/skatekds.zip","Supported":true,"Note":"Native six-ROM layout. Graphics hack, not an original title.","Parts":[{"Socket":"6D","Name":"mds-sm4-4__1dor6d_e.1d or 6d","SHA1":"08162A7C987F1939D09BEBDB676F596C86ABF465","CRC32":"BE4D5436"},{"Socket":"6C","Name":"mds-sm4-4__1cor6c_e.1c or 6c","SHA1":"DE4494E4DD52F7F7B04CF1D9019FD89FB90EACA9","CRC32":"5E3FB550"},{"Socket":"6B","Name":"mds-sm4-4__1bor6b_e.1b or 6b","SHA1":"8563CEACA664CF4495EF1020C07179CA7E4AF9F3","CRC32":"B1B87893"},{"Socket":"6A","Name":"mds-sm4-4__1aor6a_e.1a or 6a","SHA1":"F17DB88CE0C9BF1ED88DC16B9650F11D10835CEC","CRC32":"1ABF053C"},{"Socket":"8B","Name":"__skatekds,.2b","SHA1":"B9A25C906D1861C89E2E40E878A34D318DAF6619","CRC32":"F3980303"},{"Socket":"8A","Name":"__skatekds,.2a","SHA1":"B6C32791481FAFDDC8504ADB4EAED30A2FB3A03E","CRC32":"7A0AB7EB"}]},
{"Set":"cluclu","Title":"Vs. Clu Clu Land","PPU":"RP2C04-0004","CompatiblePPUs":["RP2C04-0004"],"Category":"6ROMs","Path":"RP2C04-0004/6ROMs/cluclu.zip","Supported":true,"Note":"Native six-ROM layout.","Parts":[{"Socket":"6D","Name":"cl.6d","SHA1":"47D847632145D8160D006F014F9E0A7483783D0E","CRC32":"1E9F97C9"},{"Socket":"6C","Name":"cl.6c","SHA1":"03827B31D47D2A8A132BF9944FEE724C6C1C6D2E","CRC32":"E8B843A7"},{"Socket":"6B","Name":"cl.6b","SHA1":"A68E8A97899E850884CB9484FE539B86C419F10F","CRC32":"418EE9EA"},{"Socket":"6A","Name":"cl.6a","SHA1":"8E53DE132DB2E1299BD8F2329758F3CCB096584A","CRC32":"5E8A8457"},{"Socket":"8B","Name":"cl.8b","SHA1":"2569D59FD880CFC2EB4638294D1429BA749F5DCB","CRC32":"960D9A6C"},{"Socket":"8A","Name":"cl.8a","SHA1":"33D9E6D2A3233EE311C2CEF2D0A425DED2CF3B0F","CRC32":"E3139791"}]},
{"Set":"excitebkj","Title":"Vs. Excitebike (set EB4-4 A)","PPU":"RP2C04-0004","CompatiblePPUs":["RP2C04-0004"],"Category":"6ROMs","Path":"RP2C04-0004/6ROMs/excitebkj.zip","Supported":true,"Note":"Native six-ROM layout.","Parts":[{"Socket":"6D","Name":"mds-eb4-4 a.6d","SHA1":"F3313700955498800A3D59C523BA2A4E0CF443BC","CRC32":"6AA87037"},{"Socket":"6C","Name":"mds-eb4-4 a.6c","SHA1":"A8B3E8DEB1E625D764AAFFE86A513BC7EDE51A46","CRC32":"BDB317DB"},{"Socket":"6B","Name":"mds-eb4-4 a.6b","SHA1":"EF0F44D98464B7DAB7C51BE4379242F7A4E4FCDD","CRC32":"D1AFE2DD"},{"Socket":"6A","Name":"mds-eb4-4 a.6a","SHA1":"6CE2F395B3F407671A87C6E1133AB63A637022F2","CRC32":"46711D0E"},{"Socket":"8B","Name":"mds-eb4-4 a.8b","SHA1":"7EBD0DAC976ABE8636F4F75A3B2A473D7A54934D","CRC32":"62A76C52"},{"Socket":"8A","Name":"mds-eb4-4 a.8a","SHA1":"C14706E6A5524F81E79C101E32DEEF9F3D60DE3F","CRC32":"A9B49A05"}]},
{"Set":"iceclimba","Title":"Vs. Ice Climber (set IC4-4 ?)","PPU":"RP2C04-0004","CompatiblePPUs":["RP2C04-0004"],"Category":"6ROMs","Path":"RP2C04-0004/6ROMs/iceclimba.zip","Supported":true,"Note":"Native six-ROM layout.","Parts":[{"Socket":"6D","Name":"mds-ic4-4.1d","SHA1":"900F1EFE5E8005EE8CDCCBF5039914DFE466AA3D","CRC32":"65E21765"},{"Socket":"6C","Name":"mds-ic4-4.1c","SHA1":"04708A9E429CBDDAB6988FF7B3EC5AA0109F6228","CRC32":"A7909C51"},{"Socket":"6B","Name":"mds-ic4-4.1b","SHA1":"BED673211F2251D4112EA41C4A1F917FEE32D93C","CRC32":"7FB3CC21"},{"Socket":"6A","Name":"mds-ic4-4.1a","SHA1":"7D7B34894CAAB41AC51CA9C89D09E72053798784","CRC32":"BF196BF7"},{"Socket":"8B","Name":"mds-ic4-4 b.8b","SHA1":"4CF94D711CDB5715D14F1AB3CADEC245E0ADFB1E","CRC32":"331460B4"},{"Socket":"8A","Name":"mds-ic4-4 b.8a","SHA1":"676E0AB574DEC08DF562C6F278E8A9CC7C8AFA41","CRC32":"4EC44FB3"}]},
{"Set":"iceclimb","Title":"Vs. Ice Climber (set IC4-4 B-1)","PPU":"RP2C04-0004","CompatiblePPUs":["RP2C04-0004"],"Category":"6ROMs","Path":"RP2C04-0004/6ROMs/iceclimb.zip","Supported":true,"Note":"Native six-ROM layout.","Parts":[{"Socket":"6D","Name":"mds-ic4-4 b.6d","SHA1":"3BA6228AC8011371FC36CE9DDE4FC158A81A99A2","CRC32":"0EA5F9CB"},{"Socket":"6C","Name":"mds-ic4-4 b.6c","SHA1":"F40812D4275DABAAC6F9539E1300C08D07992654","CRC32":"51FE438E"},{"Socket":"6B","Name":"mds-ic4-4 b-1.6b","SHA1":"F798DA6C107926790026D4A4D384961DBFF2380E","CRC32":"A8AFDC62"},{"Socket":"6A","Name":"mds-ic4-4 b.6a","SHA1":"0FB913853DECEBEC1D5D15EE5ADC8027CD66F016","CRC32":"96505D4D"},{"Socket":"8B","Name":"mds-ic4-4 b.8b","SHA1":"4CF94D711CDB5715D14F1AB3CADEC245E0ADFB1E","CRC32":"331460B4"},{"Socket":"8A","Name":"mds-ic4-4 b.8a","SHA1":"676E0AB574DEC08DF562C6F278E8A9CC7C8AFA41","CRC32":"4EC44FB3"}]},
{"Set":"iceclmrd","Title":"Vs. Ice Climber Dual (set IC4-4 A-1)","PPU":"RP2C04-0004","CompatiblePPUs":["RP2C04-0004"],"Category":"DualSystem","Path":"RP2C04-0004/DualSystem/iceclmrd.zip","Supported":false,"Note":"Requires special hardware or a different ROM layout; not supported by this six-socket builder.","Parts":[]},
{"Set":"balonfgt","Title":"Vs. Balloon Fight (set BF4 A-3)","PPU":"RP2C04-0003","CompatiblePPUs":["RP2C04-0003"],"Category":"DualSystem","Path":"RP2C04-0003/DualSystem/balonfgt.zip","Supported":false,"Note":"Requires special hardware or a different ROM layout; not supported by this six-socket builder.","Parts":[]},
{"Set":"goonies","Title":"Vs. The Goonies (set E)","PPU":"RP2C04-0003","CompatiblePPUs":["RP2C04-0003"],"Category":"Daughterboard-Mapper","Path":"RP2C04-0003/Daughterboard-Mapper/goonies.zip","Supported":false,"Note":"Requires special hardware or a different ROM layout; not supported by this six-socket builder.","Parts":[]},
{"Set":"drmario","Title":"Vs. Dr. Mario","PPU":"RP2C04-0003","CompatiblePPUs":["RP2C04-0003"],"Category":"Daughterboard-Mapper","Path":"RP2C04-0003/Daughterboard-Mapper/drmario.zip","Supported":false,"Note":"Requires special hardware or a different ROM layout; not supported by this six-socket builder.","Parts":[]},
{"Set":"tkoboxng","Title":"Vs. T.K.O. Boxing","PPU":"RP2C04-0003","CompatiblePPUs":["RP2C04-0003"],"Category":"Daughterboard-Mapper","Path":"RP2C04-0003/Daughterboard-Mapper/tkoboxng.zip","Supported":false,"Note":"Requires special hardware or a different ROM layout; not supported by this six-socket builder.","Parts":[]},
{"Set":"excitebko","Title":"Vs. Excitebike (set EB4-3 ?)","PPU":"RP2C04-0003","CompatiblePPUs":["RP2C04-0003"],"Category":"6ROMs","Path":"RP2C04-0003/6ROMs/excitebko.zip","Supported":true,"Note":"Native six-ROM layout.","Parts":[{"Socket":"6D","Name":"mds-eb4-3.1d","SHA1":"38D878041976386E8608C73133040B18D0E4B9CD","CRC32":"7E54DF1D"},{"Socket":"6C","Name":"mds-eb4-3.1c","SHA1":"6AEBF13C415E3246EDF7DAA847533B7E3AE0425F","CRC32":"89BAAE91"},{"Socket":"6B","Name":"mds-eb4-3.1b","SHA1":"078F24CE02F5FB91D7ED7FA59AEC8EFBEC38AED1","CRC32":"4C0C2098"},{"Socket":"6A","Name":"mds-eb4-3.1a","SHA1":"89E3BD5F42B5B5E869EE46AFE4F25A1A17D3814D","CRC32":"B9AB7110"},{"Socket":"8B","Name":"mds-eb4-3.2b","SHA1":"D8544B9A0A9D8719AB601FA9C68C4305385B14C7","CRC32":"80BE1F50"},{"Socket":"8A","Name":"mds-eb4-3.2a","SHA1":"C14706E6A5524F81E79C101E32DEEF9F3D60DE3F","CRC32":"A9B49A05"}]},
{"Set":"excitebk","Title":"Vs. Excitebike (set EB4-3 E)","PPU":"RP2C04-0003","CompatiblePPUs":["RP2C04-0003"],"Category":"6ROMs","Path":"RP2C04-0003/6ROMs/excitebk.zip","Supported":true,"Note":"Native six-ROM layout.","Parts":[{"Socket":"6D","Name":"mds-eb4-3e.1d","SHA1":"CA721E47E5DBE72D6F231D9B20B1CA33304C5370","CRC32":"F58A392E"},{"Socket":"6C","Name":"mds-eb4-3e.1c","SHA1":"F3F49644F7E2887E14655E8934C7C75D4B92968E","CRC32":"6AE01102"},{"Socket":"6B","Name":"mds-eb4-3e.1b","SHA1":"81C9EBAC895DFBC5C451B4B32E5990ABA3734714","CRC32":"FBC53465"},{"Socket":"6A","Name":"mds-eb4-3e.1a","SHA1":"F559517C735847E2AD622418B8FA525D9C9ADAC3","CRC32":"E2902B4E"},{"Socket":"8B","Name":"mds-eb4-3e.2b","SHA1":"D8544B9A0A9D8719AB601FA9C68C4305385B14C7","CRC32":"80BE1F50"},{"Socket":"8A","Name":"mds-eb4-3e.2a","SHA1":"C4C2A11ADE7788BAC9DD61EA8DE319C4111D2592","CRC32":"001E8E0B"}]},
{"Set":"vssoccera","Title":"Vs. Soccer (set SC4-3 ?)","PPU":"RP2C04-0003","CompatiblePPUs":["RP2C04-0003"],"Category":"6ROMs","Path":"RP2C04-0003/6ROMs/vssoccera.zip","Supported":true,"Note":"Native six-ROM layout.","Parts":[{"Socket":"6D","Name":"mds-sc4-3.1d","SHA1":"148D9850CD80FB64E28F478891C16DAC71E67E96","CRC32":"0AC52145"},{"Socket":"6C","Name":"mds-sc4-3.1c","SHA1":"F289F5ACEC7E2A62FC569A401E7AB5200DF302F5","CRC32":"F132E794"},{"Socket":"6B","Name":"mds-sc4-3.1b","SHA1":"80E97A36C364A07CF9862202454651FB2872CD51","CRC32":"26BB7325"},{"Socket":"6A","Name":"mds-sc4-3.1a","SHA1":"8089BC49A0115225D26C4CBAAF08431376EAFA59","CRC32":"E731635A"},{"Socket":"8B","Name":"mds-sc4-3.2b","SHA1":"B35EF4C2CF071DB77CEC1B4529B43A20CFCCE172","CRC32":"307B19AB"},{"Socket":"8A","Name":"mds-sc4-3.2a","SHA1":"AA5673B57833D1F32C2CB0230A809397EC6103B4","CRC32":"7263613A"}]},
{"Set":"hogalley","Title":"Vs. Hogan's Alley (set HA4-1 E-1)","PPU":"RP2C04-0001","CompatiblePPUs":["RP2C04-0001"],"Category":"LightGun","Path":"RP2C04-0001/LightGun/hogalley.zip","Supported":false,"Note":"Requires special hardware or a different ROM layout; not supported by this six-socket builder.","Parts":[]},
{"Set":"vsfdf","Title":"Vs. Freedom Force","PPU":"RP2C04-0001","CompatiblePPUs":["RP2C04-0001"],"Category":"Daughterboard-Mapper-LightGun","Path":"RP2C04-0001/Daughterboard-Mapper-LightGun/vsfdf.zip","Supported":false,"Note":"Requires special hardware or a different ROM layout; not supported by this six-socket builder.","Parts":[]},
{"Set":"vstetris","Title":"Vs. Tetris","PPU":"RP2C04-0001","CompatiblePPUs":["2C03-Family","RP2C04-0001","RP2C04-0002","RP2C04-0003","RP2C04-0004"],"Category":"4ROMs","Path":"RP2C04-0001/4ROMs/vstetris.zip","Supported":true,"Note":"EXPERIMENTAL: absent socket(s) are filled with FF; this is not electrically equivalent to an empty socket. MAME documents alternate PPU support via DIP switches; set the title-specific DIP settings.","Parts":[{"Socket":"6C","Name":"a000.6c","SHA1":"463F62AEC3F26D70B35E804398A38BAF8F41A5E3","CRC32":"92A1CF10"},{"Socket":"6B","Name":"c000.6b","SHA1":"27D91B957FF0B3ABD5567341574318548470FB3C","CRC32":"9E9CDA9D"},{"Socket":"6A","Name":"e000.6a","SHA1":"2F2150138C023CB7962F3E04D34BD01BE9FA2E24","CRC32":"BFEAF6C1"},{"Socket":"8B","Name":"char.8b","SHA1":"ED734994D164C4B59794249A13BCE333896B3EE5","CRC32":"51E8D403"}]},
{"Set":"vsbballjb","Title":"Vs. Baseball (Japan, set BA A-1)","PPU":"RP2C04-0001","CompatiblePPUs":["RP2C04-0001"],"Category":"DualSystem","Path":"RP2C04-0001/DualSystem/vsbballjb.zip","Supported":false,"Note":"Requires special hardware or a different ROM layout; not supported by this six-socket builder.","Parts":[]},
{"Set":"vsbballja","Title":"Vs. Baseball (Japan, set BA A-2)","PPU":"RP2C04-0001","CompatiblePPUs":["RP2C04-0001"],"Category":"DualSystem","Path":"RP2C04-0001/DualSystem/vsbballja.zip","Supported":false,"Note":"Requires special hardware or a different ROM layout; not supported by this six-socket builder.","Parts":[]},
{"Set":"vsbballj","Title":"Vs. Baseball (Japan, set BA A-3)","PPU":"RP2C04-0001","CompatiblePPUs":["RP2C04-0001"],"Category":"DualSystem","Path":"RP2C04-0001/DualSystem/vsbballj.zip","Supported":false,"Note":"Requires special hardware or a different ROM layout; not supported by this six-socket builder.","Parts":[]},
{"Set":"vsbball","Title":"Vs. Baseball (US, set BA E-1)","PPU":"RP2C04-0001","CompatiblePPUs":["RP2C04-0001"],"Category":"DualSystem","Path":"RP2C04-0001/DualSystem/vsbball.zip","Supported":false,"Note":"Requires special hardware or a different ROM layout; not supported by this six-socket builder.","Parts":[]},
{"Set":"vsgradus","Title":"Vs. Gradius (US, set GR E)","PPU":"RP2C04-0001","CompatiblePPUs":["RP2C04-0001"],"Category":"Daughterboard-Mapper","Path":"RP2C04-0001/Daughterboard-Mapper/vsgradus.zip","Supported":false,"Note":"Requires special hardware or a different ROM layout; not supported by this six-socket builder.","Parts":[]},
{"Set":"nvs_platoon","Title":"Vs. Platoon","PPU":"RP2C04-0001","CompatiblePPUs":["RP2C04-0001"],"Category":"Daughterboard-Mapper","Path":"RP2C04-0001/Daughterboard-Mapper/nvs_platoon.zip","Supported":false,"Note":"Requires special hardware or a different ROM layout; not supported by this six-socket builder.","Parts":[]},
{"Set":"supxevs","Title":"Vs. Super Xevious","PPU":"RP2C04-0001","CompatiblePPUs":["RP2C04-0001"],"Category":"Daughterboard-Mapper","Path":"RP2C04-0001/Daughterboard-Mapper/supxevs.zip","Supported":false,"Note":"Requires special hardware or a different ROM layout; not supported by this six-socket builder.","Parts":[]},
{"Set":"vsskykid","Title":"Vs. Super SkyKid","PPU":"RP2C04-0001","CompatiblePPUs":["RP2C04-0001"],"Category":"Daughterboard-Mapper","Path":"RP2C04-0001/Daughterboard-Mapper/vsskykid.zip","Supported":false,"Note":"Requires special hardware or a different ROM layout; not supported by this six-socket builder.","Parts":[]},
{"Set":"rbibba","Title":"Vs. Atari R.B.I. Baseball (set 2)","PPU":"RP2C04-0001","CompatiblePPUs":["RP2C04-0001"],"Category":"Daughterboard-Mapper","Path":"RP2C04-0001/Daughterboard-Mapper/rbibba.zip","Supported":false,"Note":"Requires special hardware or a different ROM layout; not supported by this six-socket builder.","Parts":[]},
{"Set":"rbibb","Title":"Vs. Atari R.B.I. Baseball (set 1)","PPU":"RP2C04-0001","CompatiblePPUs":["RP2C04-0001"],"Category":"Daughterboard-Mapper","Path":"RP2C04-0001/Daughterboard-Mapper/rbibb.zip","Supported":false,"Note":"Requires special hardware or a different ROM layout; not supported by this six-socket builder.","Parts":[]},
{"Set":"nvs_machridera","Title":"Vs. Mach Rider (Fighting Course Version, set MR4-1 A)","PPU":"RP2C04-0001","CompatiblePPUs":["RP2C04-0001"],"Category":"6ROMs","Path":"RP2C04-0001/6ROMs/nvs_machridera.zip","Supported":true,"Note":"Native six-ROM layout.","Parts":[{"Socket":"6D","Name":"mds-mr4-1 a.1d or 6d","SHA1":"FC5982A93791608A20E5EC9E3A4B71D702BDA354","CRC32":"AB7E0594"},{"Socket":"6C","Name":"mds-mr4-1 a.1c or 6c","SHA1":"C799E40D0EBD1447032D8767FB2CAEEE6B33F31A","CRC32":"D4A341C3"},{"Socket":"6B","Name":"mds-mr4-1 a.1b or 6b","SHA1":"91F3A0E1E91BDBB61721E9777009299F7E8EFA96","CRC32":"CBDCFECE"},{"Socket":"6A","Name":"mds-mr4-1 a.1a or 6a","SHA1":"AB30F84597CBF470A02A2D083587CDC589A29A3C","CRC32":"E5B1E350"},{"Socket":"8B","Name":"mds-mr4-1 a.2b or 8b","SHA1":"2B5546AA9F140277D611D6D5516B1343E5E672A0","CRC32":"59867E36"},{"Socket":"8A","Name":"mds-mr4-1 a.2a or 8a","SHA1":"3D6321681FBE256D7C71037205D45D22FC264569","CRC32":"CCFEDC5A"}]},
{"Set":"vspinbal","Title":"Vs. Pinball (US, set PN4 E-1)","PPU":"RP2C04-0001","CompatiblePPUs":["RP2C04-0001"],"Category":"6ROMs","Path":"RP2C04-0001/6ROMs/vspinbal.zip","Supported":true,"Note":"Native six-ROM layout.","Parts":[{"Socket":"6D","Name":"mds-pn4_1__6d_e.6d","SHA1":"D5165959C3569F5EBCCD03D2CAD4714F9240CC4C","CRC32":"69FC575E"},{"Socket":"6C","Name":"mds-pn4_1__6c_e.6c","SHA1":"D20FFB156BEA1F474AD7D9776E217CB05048F00F","CRC32":"FA9472D2"},{"Socket":"6B","Name":"mds-pn4_1__6b_e.6b","SHA1":"03F3A27D806C61FEF13B0D8B2D8B9A15EE968E80","CRC32":"F57D89C5"},{"Socket":"6A","Name":"mds-pn4_1__6a_e.6a","SHA1":"930BED577BFC75B03D064DC0EF523C45186FC3C4","CRC32":"640C4741"},{"Socket":"8B","Name":"mds-pn4_1__8b_e.8b","SHA1":"950113952E6D356E45E03479BA5DD5A8CB131609","CRC32":"8822EE9E"},{"Socket":"8A","Name":"mds-pn4_1__8a_e.8a","SHA1":"C00C5F15A33611BFE3AD420B93B1CC2CAE011C3E","CRC32":"CBE98A28"}]},
{"Set":"btlecity","Title":"Vs. Battle City","PPU":"RP2C04-0001","CompatiblePPUs":["2C03-Family","RP2C04-0001","RP2C04-0002","RP2C04-0003","RP2C04-0004"],"Category":"6ROMs","Path":"RP2C04-0001/6ROMs/btlecity.zip","Supported":true,"Note":"Native six-ROM layout. MAME documents alternate PPU support via DIP switches; set the title-specific DIP settings.","Parts":[{"Socket":"6D","Name":"bc.1d","SHA1":"F3313700955498800A3D59C523BA2A4E0CF443BC","CRC32":"6AA87037"},{"Socket":"6C","Name":"bc.1c","SHA1":"A8B3E8DEB1E625D764AAFFE86A513BC7EDE51A46","CRC32":"BDB317DB"},{"Socket":"6B","Name":"bc.1b","SHA1":"BA90D8178A23CAEDBF0E7188256B7CBFEBF35EEB","CRC32":"1A0088B8"},{"Socket":"6A","Name":"bc.1a","SHA1":"E4E73E4DCAA5C2374D7E3844D6D3FDB192AC9674","CRC32":"86307C89"},{"Socket":"8B","Name":"bc.2b","SHA1":"DB1A18083667FDAF6CDD9ED7666BEC6BF6E39F29","CRC32":"634F68BD"},{"Socket":"8A","Name":"bc.2a","SHA1":"C14706E6A5524F81E79C101E32DEEF9F3D60DE3F","CRC32":"A9B49A05"}]}
]
'@
$Catalog = @($CatalogJson | ConvertFrom-Json)

# ---- Helpers ----
function Assert-Step([string]$Message, [string]$Token = 'YES') {
    if ((Read-Host "$Message Type $Token to continue").Trim() -cne $Token) {
        throw 'Cancelled. No further changes made.'
    }
}

function Get-Digest {
    param([byte[]]$Bytes, [ValidateSet('SHA1','SHA256')][string]$Algorithm = 'SHA256')
    $hasher = if ($Algorithm -eq 'SHA1') { [Security.Cryptography.SHA1]::Create() } else { [Security.Cryptography.SHA256]::Create() }
    try { return [BitConverter]::ToString($hasher.ComputeHash($Bytes)).Replace('-','') }
    finally { $hasher.Dispose() }
}

function Join-BankBytes {
    param([byte[][]]$Chunks)
    if ($Chunks.Count -ne 4) { throw 'Exactly four banks required.' }
    $image = [byte[]]::new($ImageSize)
    for ($i = 0; $i -lt 4; $i++) {
        if ($Chunks[$i].Length -ne $BankSize) { throw "Bank $i is not 8192 bytes." }
        [Array]::Copy($Chunks[$i], 0, $image, $i * $BankSize, $BankSize)
    }
    return ,$image
}

function Get-BankBytes {
    param([byte[]]$Image, [ValidateRange(0,3)][int]$Bank)
    if ($Image.Length -ne $ImageSize) { throw 'Image is not 32768 bytes.' }
    $slice = [byte[]]::new($BankSize)
    [Array]::Copy($Image, $Bank * $BankSize, $slice, 0, $BankSize)
    return ,$slice
}

function New-BlankBank {
    $bytes = [byte[]]::new($BankSize)
    for ($i=0; $i -lt $bytes.Length; $i++) { $bytes[$i] = 255 }
    return ,$bytes
}

function Get-LocalPath([string]$Relative) {
    return [IO.Path]::GetFullPath((Join-Path $Root $Relative))
}

function Test-SetPresent($Game) {
    if ($Game.Set -eq 'SMB4_BU') {
        foreach ($part in $Game.Parts) {
            if (-not (Test-Path -LiteralPath (Join-Path (Get-LocalPath $Game.Path) $part.Name) -PathType Leaf)) { return $false }
        }
        return $true
    }
    return (Test-Path -LiteralPath (Get-LocalPath $Game.Path) -PathType Leaf)
}

function Show-Catalog {
    foreach ($g in ($Catalog | Sort-Object PPU,Category,Set)) {
        $status = if (-not (Test-SetPresent $g)) { 'MISSING' } elseif (-not $g.Supported) { 'BLOCKED' } elseif ($g.Parts.Count -lt 6) { 'EXPERIMENTAL' } else { 'SELECTABLE' }
        [pscustomobject]@{Set=$g.Set; Title=$g.Title; PPU=$g.PPU; Category=$g.Category; Status=$status; Path=$g.Path}
    }
}

# Read 8 KiB ZIP members in memory; do not extract archive paths or alter inputs.
# Cache the selected archive(s) to keep repeated bank choices fast.
$ZipCache = @{}
function Get-ZipIndex([string]$Path) {
    if ($ZipCache.ContainsKey($Path)) { return $ZipCache[$Path] }
    $rows = [Collections.Generic.List[object]]::new()
    $zip = [IO.Compression.ZipFile]::OpenRead($Path)
    try {
        foreach ($entry in ($zip.Entries | Sort-Object FullName)) {
            if ($entry.Length -ne $BankSize) { continue }
            $stream = $entry.Open()
            $ms = [IO.MemoryStream]::new()
            try {
                # Read at most 8193 bytes (reject corrupt/oversized entries).
                $buf = [byte[]]::new($BankSize + 1)
                $n = 0
                while ($n -lt $buf.Length) {
                    $read = $stream.Read($buf, $n, $buf.Length - $n)
                    if ($read -eq 0) { break }
                    $n += $read
                }
                if ($n -ne $BankSize) { throw "Invalid ZIP member size: $Path :: $($entry.FullName)" }
                $ms.Write($buf, 0, $n)
                $bytes = $ms.ToArray()
                $rows.Add([pscustomobject]@{Archive=$Path; Member=$entry.FullName; Bytes=$bytes; SHA1=(Get-Digest $bytes SHA1); SHA256=(Get-Digest $bytes SHA256)})
            } finally { $stream.Dispose(); $ms.Dispose() }
        }
    } finally { $zip.Dispose() }
    $ZipCache[$Path] = $rows.ToArray()
    return $ZipCache[$Path]
}

# Exact cryptographic identity, not a filename guess. For split/merged collections,
# another local archive may supply an identical member. This is opt-in per build.
$script:FallbackApproved = $false
$script:FallbackAsked = $false
function Find-Part($Game, $Part) {
    if ($Game.Set -eq 'SMB4_BU') {
        $file = Join-Path (Get-LocalPath $Game.Path) $Part.Name
        $bytes = [IO.File]::ReadAllBytes($file)
        if ($bytes.Length -ne $BankSize -or (Get-Digest $bytes SHA256) -ne $Part.SHA256 -or (Get-Digest $bytes SHA1) -ne $Part.SHA1) {
            throw "Original backup identity mismatch: $file"
        }
        return [pscustomobject]@{Archive=$file;Member='(raw file)';Bytes=$bytes;SHA1=(Get-Digest $bytes SHA1);SHA256=(Get-Digest $bytes SHA256)}
    }
    $archive = Get-LocalPath $Game.Path
    $match = Get-ZipIndex $archive | Where-Object SHA1 -eq $Part.SHA1 | Select-Object -First 1
    if (-not $match) {
        if (-not $script:FallbackAsked) {
            Write-Host "Missing expected member: $($Part.Name) in $($Game.Set). This can occur with split MAME sets." -ForegroundColor Yellow
            $script:FallbackApproved = ((Read-Host 'Search other local library ZIPs for exact SHA-1 matches only? Type YES') -ceq 'YES')
            $script:FallbackAsked = $true
        }
        if ($script:FallbackApproved) {
            foreach ($other in ($Catalog | Where-Object { $_.Path.EndsWith('.zip') -and $_.Set -ne $Game.Set } | Sort-Object Set)) {
                $otherPath = Get-LocalPath $other.Path
                if (-not (Test-Path -LiteralPath $otherPath -PathType Leaf)) { continue }
                $match = Get-ZipIndex $otherPath | Where-Object SHA1 -eq $Part.SHA1 | Select-Object -First 1
                if ($match) { break }
            }
        }
    }
    if (-not $match) { throw "Missing expected 8 KiB member $($Game.Set) / $($Part.Socket) / $($Part.Name) / SHA1 $($Part.SHA1). No output written." }
    $sha256Property = $Part.PSObject.Properties['SHA256']
    if ($null -ne $sha256Property -and $match.SHA256 -ne $sha256Property.Value) { throw "SHA-256 mismatch: $($Game.Set) / $($Part.Socket)" }
    return $match
}

function Read-Choice([string]$Prompt, [int]$Max, [int]$Default = 0) {
    while ($true) {
        $a = (Read-Host "$Prompt$(if ($Default -gt 0) { " [$Default]" })").Trim()
        if ($a -eq '' -and $Default -gt 0) { return $Default }
        if ($a -match '^\d+$') {
            $v = 0
            if ([int]::TryParse($a,[ref]$v) -and $v -ge 1 -and $v -le $Max) { return $v }
        }
        if ($a -eq 'q') { throw 'Cancelled.' }
        Write-Host "Enter a number from 1 to $Max, or Q to quit." -ForegroundColor Yellow
    }
}

function Invoke-SelfTest {
    $chunks = [Collections.Generic.List[byte[]]]::new()
    foreach ($v in @(0x11,0x33,0x55,0xFF)) {
        $b = [byte[]]::new($BankSize)
        for ($i=0; $i -lt $b.Length; $i++) { $b[$i] = [byte]$v }
        $chunks.Add($b)
    }
    $image = Join-BankBytes -Chunks ($chunks.ToArray())
    for ($k=0; $k -lt 4; $k++) {
        if ((Get-Digest (Get-BankBytes $image $k)) -ne (Get-Digest $chunks[$k])) { throw "Self-test failed at bank $k." }
    }
    if ((Get-Digest (New-BlankBank)) -ne (Get-Digest $chunks[3])) { throw 'FF padding self-test failed.' }
    $image[8192] = 0 # Simulate wrong data in one bank.
    if ((Get-Digest (Get-BankBytes $image 1)) -eq (Get-Digest $chunks[1])) { throw 'Corruption test failed.' }
    Write-Host 'PASS: 32 KiB assembly, four bank offsets, FF padding and corruption detection. Synthetic data only.' -ForegroundColor Green
}

function Invoke-Verify {
    if ([string]::IsNullOrWhiteSpace($RunDirectory)) { $RunDirectory = Read-Host 'Path to completed EPROM_Builds run directory' }
    if ([string]::IsNullOrWhiteSpace($DumpDirectory)) { $DumpDirectory = Read-Host 'Directory containing six independent programmer readbacks' }
    $run = (Resolve-Path -LiteralPath $RunDirectory).Path
    $dumps = (Resolve-Path -LiteralPath $DumpDirectory).Path
    if ($run -eq $dumps) { throw 'Readbacks must be in a separate directory from the programming images.' }
    if (-not (Test-Path -LiteralPath (Join-Path $run 'BUILD_COMPLETE.txt') -PathType Leaf)) { throw 'Not a completed build.' }
    $manifest = Get-Content -LiteralPath (Join-Path $run 'Manifest.json') -Raw | ConvertFrom-Json
    if ($manifest.FormatVersion -ne $FormatVersion -or @($manifest.Images).Count -ne 6 -or @($manifest.Sources).Count -ne 24) { throw 'Unexpected manifest schema or counts.' }
    $expectedSockets = if ($manifest.Side -eq 'MAIN') { @('1A','1B','1C','1D','2A','2B') } elseif ($manifest.Side -eq 'SUB') { $Sockets } else { throw 'Invalid side in manifest.' }
    if (@($manifest.Images.Socket | Sort-Object -Unique).Count -ne 6) { throw 'Duplicate socket in manifest.' }

    Write-Host 'Both the saved programming images and programmer dumps will be checked against the manifest.' -ForegroundColor Cyan
    Assert-Step 'Verify that each readback is from the correct physical EPROM and uses the same filename as the programming image.'
    $results = [Collections.Generic.List[object]]::new()
    foreach ($expected in $manifest.Images) {
        if ($expected.Socket -notin $expectedSockets -or $expected.File -cne "$($expected.Socket)_27C256.bin") { throw 'Invalid manifest filename.' }
        $reference = Join-Path $run $expected.File
        if (-not (Test-Path -LiteralPath $reference -PathType Leaf)) { throw "Reference image missing: $reference" }
        $refBytes = [IO.File]::ReadAllBytes($reference)
        if ($refBytes.Length -ne $ImageSize -or (Get-Digest $refBytes) -ne $expected.SHA256) { throw "Reference image failed integrity check: $reference" }
        $dump = Join-Path $dumps $expected.File
        if (-not (Test-Path -LiteralPath $dump -PathType Leaf)) {
            $results.Add([pscustomobject]@{Socket=$expected.Socket;File=$expected.File;Bytes=0;SHA256='';ExpectedSHA256=$expected.SHA256;BadBanks='';Status='MISSING'})
            continue
        }
        $data = [IO.File]::ReadAllBytes($dump)
        $sha = Get-Digest $data
        $bad = [Collections.Generic.List[int]]::new()
        if ($data.Length -eq $ImageSize) {
            for ($k=0; $k -lt 4; $k++) {
                if ((Get-Digest (Get-BankBytes $data $k)) -ne (Get-Digest (Get-BankBytes $refBytes $k))) { $bad.Add($k) }
            }
        }
        $status = if ($data.Length -ne $ImageSize) { 'WRONG_SIZE' } elseif ($sha -ne $expected.SHA256 -or $bad.Count -gt 0) { 'FAIL' } else { 'PASS' }
        $results.Add([pscustomobject]@{Socket=$expected.Socket;File=$expected.File;Bytes=$data.Length;SHA256=$sha;ExpectedSHA256=$expected.SHA256;BadBanks=($bad -join ',');Status=$status})
    }
    $results | Format-Table Socket,Bytes,Status,BadBanks,SHA256 -AutoSize | Out-Host
    $report = Join-Path $run ('Verify_' + (Get-Date -Format 'yyyyMMdd_HHmmss_fff') + '_' + [Guid]::NewGuid().ToString('N').Substring(0,6) + '.csv')
    $results | Export-Csv -LiteralPath $report -NoTypeInformation -Encoding utf8
    Write-Host "Saved verification report: $report"
    if (@($results | Where-Object Status -ne 'PASS').Count -gt 0) { throw 'Verification failed. Do not install failed or missing EPROMs.' }
    Write-Host 'PASS: all six independent 32 KiB dumps match their reference image and all four banks.' -ForegroundColor Green
}

function Invoke-Build {
    Write-Host 'UniSystem 27C256 ROM bank builder | six sockets, four banks each' -ForegroundColor Cyan
    Write-Host "Library root: $Root"
    Write-Host 'P0 default = verified SMB, Ice Climber, Excitebike (Japan), Clu Clu Land.'
    Write-Host 'Output only; will never erase/program hardware or modify any source.'
    Write-Host 'Choose actual installed PPU. Alternate PPU support may require title-specific DIP settings.'
    for ($i=0; $i -lt $PPUs.Count; $i++) { Write-Host ("{0,2}. {1}" -f ($i+1),$PPUs[$i]) }
    $ppu = $PPUs[(Read-Choice 'PPU' $PPUs.Count 1)-1]
    Write-Host '1. SUB (6A-6D, 8A-8B; existing SMB side)'
    Write-Host '2. MAIN (1A-1D, 2A-2B; other side)'
    $side = if ((Read-Choice 'Motherboard side' 2 1) -eq 1) { 'SUB' } else { 'MAIN' }
    if ($side -eq 'MAIN') { Write-Warning 'MAIN-side CPU/PPU, shared RAM ownership and dual-system compatibility must be verified separately. Image assembly does not validate hardware.' }

    $candidates = @($Catalog | Where-Object {
        $_.Supported -and $ppu -in $_.CompatiblePPUs -and (Test-SetPresent $_) -and ($_.Parts.Count -eq 6 -or $AllowPartial)
    } | Sort-Object Set)
    if ($candidates.Count -eq 0) { throw "No supported local game sets for $ppu." }
    Write-Host "`nAvailable compatible local sets:" -ForegroundColor Cyan
    for ($i=0; $i -lt $candidates.Count; $i++) {
        $g = $candidates[$i]
        Write-Host ("{0,2}. {1} [{2}; {3} ROMs]" -f ($i+1),$g.Title,$g.Set,$g.Parts.Count)
        if ($g.Parts.Count -lt 6 -or $g.PPU -ne $ppu) { Write-Host "     $($g.Note)" -ForegroundColor Yellow }
    }
    if (-not $AllowPartial) { Write-Host 'Partial 4/5-ROM sets hidden by default; use -AllowPartial for experimental builds.' }
    Write-Host 'Repeat a title to create a single-game clone across all four banks (does NOT prove A13/A14 switching).'
    Write-Host 'For full inventory and blocked sets: -Mode Catalog.'

    $defaults = @('suprmrio','iceclimb','excitebkj','cluclu')
    $selected = [Collections.Generic.List[object]]::new()
    for ($bank=0; $bank -lt 4; $bank++) {
        $defaultIndex = 0
        if ($ppu -eq 'RP2C04-0004') {
            for ($j=0; $j -lt $candidates.Count; $j++) { if ($candidates[$j].Set -eq $defaults[$bank]) { $defaultIndex=$j+1; break } }
        }
        $g = $candidates[(Read-Choice ("Bank {0} (offset 0x{1:X4})" -f $bank,($bank*$BankSize)) $candidates.Count $defaultIndex)-1]
        $selected.Add($g)
    }

    $plan = @(
        for ($bank=0; $bank -lt 4; $bank++) {
            $g = $selected[$bank]
            [pscustomobject]@{Bank=$bank; A14=(($bank -shr 1) -band 1); A13=($bank -band 1); Start=('0x{0:X4}' -f ($bank*$BankSize)); End=('0x{0:X4}' -f (($bank+1)*$BankSize-1)); Set=$g.Set; Title=$g.Title; ROMCount=$g.Parts.Count; Source=$g.Path; Note=$g.Note}
        }
    )
    Write-Host "`nReview bank plan | $ppu | $side" -ForegroundColor Cyan
    $plan | Format-Table Bank,A14,A13,Start,End,Set,ROMCount -AutoSize | Out-Host
    $plan | ForEach-Object { Write-Host ("Bank {0}: {1} - {2}" -f $_.Bank,$_.Title,$_.Note) }
    if (@($selected | Where-Object {$_.Parts.Count -lt 6}).Count) {
        Write-Warning 'Partial sets require 0xFF padding for missing physical sockets. FF is NOT equivalent to an absent EPROM. Verify physical socket mapping, graphics-bank selection and original controls before testing.'
        Assert-Step 'Acknowledge experimental partial-ROM configuration.' 'EXPERIMENTAL'
    }
    if (@($selected | Where-Object {$_.PPU -ne $ppu}).Count) {
        Assert-Step 'Acknowledge that alternate palettes require game-specific DIP switch configuration.' 'DIPS'
    }
    if (@($selected.Set | Sort-Object -Unique).Count -lt 4) { Write-Warning 'Duplicate selections reduce ability to prove every independent bank state.' }
    Assert-Step 'Confirm bank plan and start read-only input verification.'

    $sourceRows = [Collections.Generic.List[object]]::new()
    $resolved = @{}
    for ($bank=0; $bank -lt 4; $bank++) {
        $g = $selected[$bank]
        foreach ($socket in $Sockets) {
            $part = $g.Parts | Where-Object Socket -eq $socket | Select-Object -First 1
            $physical = if ($side -eq 'MAIN') { $ToMain[$socket] } else { $socket }
            if ($null -eq $part) {
                if (-not $AllowPartial -or $g.Parts.Count -ge 6) { throw "Unexpected absent ROM: $($g.Set) / $socket" }
                $bytes = New-BlankBank
                $source = [pscustomobject]@{Bank=$bank;Set=$g.Set;Socket=$physical;CanonicalSocket=$socket;Source='FF padding';Member='(unpopulated socket)';ExpectedSHA1='';SHA1=(Get-Digest $bytes SHA1);SHA256=(Get-Digest $bytes);Bytes=$BankSize;Status='PAD_FF'}
            } else {
                $match = Find-Part $g $part
                $bytes = $match.Bytes
                $source = [pscustomobject]@{Bank=$bank;Set=$g.Set;Socket=$physical;CanonicalSocket=$socket;Source=[IO.Path]::GetRelativePath($Root,$match.Archive);Member=$match.Member;ExpectedSHA1=$part.SHA1;SHA1=$match.SHA1;SHA256=$match.SHA256;Bytes=$BankSize;Status='MATCH'}
            }
            $resolved["$bank/$socket"] = $bytes
            $sourceRows.Add($source)
        }
    }
    $sourceRows | Format-Table Bank,Set,Socket,Status,SHA256 -AutoSize | Out-Host
    Write-Host 'Each selected real ROM has the expected SHA-1; original SMB also has its preserved SHA-256.' -ForegroundColor Green

    $imageRows = [Collections.Generic.List[object]]::new()
    $images = @{}
    foreach ($socket in $Sockets) {
        $chunks = [Collections.Generic.List[byte[]]]::new()
        for ($bank=0; $bank -lt 4; $bank++) { $chunks.Add($resolved["$bank/$socket"]) }
        $image = Join-BankBytes -Chunks ($chunks.ToArray())
        for ($bank=0; $bank -lt 4; $bank++) {
            if ((Get-Digest (Get-BankBytes $image $bank)) -ne (Get-Digest $resolved["$bank/$socket"])) { throw "Bank slice mismatch: $socket / $bank" }
        }
        $physical = if ($side -eq 'MAIN') { $ToMain[$socket] } else { $socket }
        $filename = "${physical}_27C256.bin"
        $images[$filename] = $image
        $imageRows.Add([pscustomobject]@{Socket=$physical;CanonicalSocket=$socket;File=$filename;Bytes=$image.Length;SHA256=(Get-Digest $image);SHA1=(Get-Digest $image SHA1)})
    }
    Write-Host "`nSix assembled images, each with four verified 8 KiB slices:" -ForegroundColor Green
    $imageRows | Format-Table Socket,File,Bytes,SHA256 -AutoSize | Out-Host
    Assert-Step 'Write new programming images and manifests to a unique directory?' 'BUILD'

    $outRoot = Join-Path $Root 'EPROM_Builds'
    New-Item -ItemType Directory -Path $outRoot -Force | Out-Null
    $runName = (Get-Date -Format 'yyyyMMdd_HHmmss') + '_' + $side + '_' + $ppu + '_' + [Guid]::NewGuid().ToString('N').Substring(0,6)
    $out = Join-Path $outRoot $runName
    New-Item -ItemType Directory -Path $out -ErrorAction Stop | Out-Null
    foreach ($row in $imageRows) {
        $file = Join-Path $out $row.File
        [IO.File]::WriteAllBytes($file, $images[$row.File])
        $readback = [IO.File]::ReadAllBytes($file)
        if ($readback.Length -ne $ImageSize -or (Get-Digest $readback) -ne $row.SHA256) { throw "Output readback failed: $file" }
        for ($bank=0; $bank -lt 4; $bank++) {
            if ((Get-Digest (Get-BankBytes $readback $bank)) -ne (Get-Digest $resolved["$bank/$($row.CanonicalSocket)"])) { throw "On-disk bank slice mismatch: $file / $bank" }
        }
    }
    $manifest = [ordered]@{FormatVersion=$FormatVersion;Created=(Get-Date).ToString('o');PPU=$ppu;Side=$side;BankSize=$BankSize;ImageSize=$ImageSize;SourceRoot=$Root;Plan=$plan;Sources=$sourceRows.ToArray();Images=$imageRows.ToArray()}
    $plan | Export-Csv -LiteralPath (Join-Path $out 'BankPlan.csv') -NoTypeInformation -Encoding utf8
    $sourceRows | Export-Csv -LiteralPath (Join-Path $out 'Sources.csv') -NoTypeInformation -Encoding utf8
    $imageRows | Export-Csv -LiteralPath (Join-Path $out 'Images.csv') -NoTypeInformation -Encoding utf8
    $manifest | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath (Join-Path $out 'Manifest.json') -Encoding utf8
    @('COMPLETE: six 32768-byte images, all SHA-256 and all 24 bank slices verified.', 'Blank-check each EPROM; select the matching 27C256 profile; program and verify.', 'Dump each chip separately to a different folder using the exact output filename.', 'Run this script with -Mode Verify and the run/readback directories.', 'Power off before changing bank selection or installing/removing chips. Verify physical address pin isolation and DIP settings.') | Set-Content -LiteralPath (Join-Path $out 'BUILD_COMPLETE.txt') -Encoding utf8
    Write-Host "`nBUILD COMPLETE: $out" -ForegroundColor Green
    Write-Host 'Program only the six .bin files. Do not program CSV/JSON or the ZIPs.'
    Write-Host 'Read each chip back under the identical filename into a separate directory, then use -Mode Verify.'
}

try {
    if ($Mode -eq 'SelfTest') { Invoke-SelfTest; exit 0 }
    $Root = (Resolve-Path -LiteralPath $Root).Path
    if (-not (Test-Path -LiteralPath $Root -PathType Container)) { throw 'Root must be a directory.' }
    if ($Mode -eq 'Verify') { Invoke-Verify; exit 0 }
    if ($Mode -eq 'Catalog') {
        Show-Catalog | Format-Table Set,PPU,Category,Status,Title -Wrap -AutoSize | Out-Host
        exit 0
    }
    Invoke-Build
    exit 0
} catch {
    Write-Host ("STOP: " + $_.Exception.Message) -ForegroundColor Red
    exit 1
}
