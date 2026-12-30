# Revelation BBS v0.96b4 unit map

The June 2, 1995 release rebuilds byte for byte from `REVELATION__rev96src` using
Turbo Pascal 7.0 dated October 5, 1992. All 92 linked units are accounted for.
The named segments in the successful TPC map identify the units at their original
paragraphs. The IDs in [the original donor survey](LINEAGE_MAP.md) appear under
“Scaffold ID” for lookup.

| Kind | Units | Registered code bytes | Exact |
| --- | ---: | ---: | ---: |
| Program | 1 | 9,136 | 1 |
| Resident | 14 | 98,160 | 14 |
| Rtl | 5 | 13,712 | 5 |
| Overlay | 72 | 555,982 | 72 |
| **Total** | **92** | **676,990** | **92** |

Registered sizes include resident paragraph padding. The complete files are
143,168 bytes of MZ EXE and 612,818 bytes of FBOV OVR, totaling 755,986 bytes.
Full-file comparisons include headers, resident data, overlay stubs, all 4,077
MZ relocations and all 28,414 FBOV fixups. The OVR has 270 entry thunks.

## Compiler and scratch build

Both unmodified scratch builds stopped with `QWK.PAS(26): Error 15: File not
found (BASICCONVERT.TPU).` The donor declares `BasicConvert` in `BASICCON.PAS`,
so the rebuild uses `BasicCon` in that declaration and the `uses` reference in
`QWK.PAS`. The staged Pascal and assembly files retain their original CP437
bytes and CRLF endings apart from those identifier replacements.

The donor’s `FC.BAT` specifies `/L /B /$D- /$G+ /$O+ /$V-`. Exhume adds
`/GD` for the map. Both forms produced the same files with the October 5
toolchain. The donor’s `LCBBS.PAS` already contains the exact release
stamp, `Revelation Release Date: Fri 6-2-1995`. Preserve this include when
rebuilding the release. Running `DOTW.EXE` regenerates it with the current date
and changes the generated files. DGROUP is `0x1E95`, from the relocated
segment word loaded into DS at System startup and the `DATA` map segment.

| Turbo Pascal 7.0 | EXE byte differences | OVR byte differences | Identical overlay payloads | Identical FBOV fixup tables |
| --- | ---: | ---: | ---: | ---: |
| October 5, 1992 | 0 | 0 | 72/72 | 72/72 |
| October 30, 1992 retail | 4,839 | 1,166 | 18/72 | 71/72 |
| Retail `TPC.EXE` with October 5 `TURBO.TPL` | 0 | 169 | 71/72 | 71/72 |
| October 5 `TPC.EXE` with retail `TURBO.TPL` | 4,839 | 1,001 | 18/72 | 72/72 |

Using the full program keeps the linked routines and references in context for
the RTL comparison. October 5 matches the bytes and MZ relocation positions
for all five RTL units. October 30 matches `DOS`, `OVERLAY` and `PRINTER`,
with 51 differing `CRT` bytes and 4,357 differing `SYSTEM` bytes. Its
`SYSTEM` relocation-position set also differs. The map contains no `WINDOS`,
`OBJECTS`, or other Borland library segment.

The mixed-toolchain builds pin both components independently. The October 5
`TURBO.TPL` reproduces the resident executable with either compiler. The
retail `TPC.EXE` changes the `MYIO` overlay payload and its fixup table even
with the October 5 RTL.

## Units

Each listed Pascal file from the 0.96 source donor matches in the exact build.
RTL rows use the October 5 `TURBO.TPL`. “Shared text” lists the strongest
related file with at least three shared literals from the Renegade Y2K or
Telegard 2.5 source scans. Those hits are evidence of related code, and the
full rebuild establishes which donor supplied the matching implementation.
The available Telegard tree is `TELEGARD__tg25src`.

| Scaffold ID | Pascal name | Stub or code para | Bytes | Exact source | Shared text or implementation notes |
| --- | --- | ---: | ---: | --- | --- |
| `REVELATE` | `Revelation` | `0000` | 9,136 | `REVELATE.PAS` | Main program. Telegard `BBS.PAS` (3 hits) |
| `RES00` | `Unc` | `023E` | 128 | `UNC.PAS` | TheDraw crunched graphics decoder |
| `RES01` | `Menus` | `024F` | 11,104 | `MENUS.PAS` | Renegade `menus.pas` (9 hits). Telegard `MENUS.PAS` (17 hits) |
| `RES02` | `conf` | `0505` | 672 | `CONF.PAS` | Conference initialization |
| `RES03` | `BasicConvert` | `0545` | 288 | `BASICCON.PAS` | Donor identifier `BasicConvert`, shortened for DOS |
| `RES04` | `Rumors` | `0557` | 4,672 | `RUMORS.PAS` | — |
| `RES05` | `Common` | `06DC` | 50,976 | `COMMON.PAS` | Shared BBS routines and records. Renegade `common.pas` (4 hits). Telegard `COMMON.PAS` (6 hits) |
| `RES06` | `uconfig` | `1365` | 14,048 | `UCONFIG.PAS` | — |
| `RES07` | `mmodem` | `170C` | 2,896 | `MMODEM.PAS` | — |
| `RES08` | `CFGLISTS` | `17D1` | 896 | `CFGLISTS.PAS` | — |
| `RES09` | `ExecFunc` | `1828` | 5,536 | `EXECFUNC.PAS` | Thomas Wagner swap/EXEC wrapper, links `SPAWNP.OBJ` |
| `RES10` | `tpansi` | `1982` | 3,088 | `TPANSI.PAS` | ANSI driver, links `FASTOUT.OBJ` |
| `RES11` | `SCRLBK` | `1A43` | 1,680 | `SCRLBK.PAS` | Sysop console scrollback |
| `RES12` | `tmpcom` | `1AAF` | 2,064 | `TMPCOM.PAS` | Serial/FOSSIL driver, links `TMPCOM.OBJ` |
| `RES13` | `Printer` | `1B30` | 64 | `TURBO.TPL` | — |
| `RES14` | `DESQview` | `1B39` | 112 | `DESQVIEW.PAS` | Joel Bergen’s DESQview support |
| `RES15` | `Overlay` | `1B40` | 1,872 | `TURBO.TPL` | — |
| `RES16` | `Dos` | `1BB5` | 1,280 | `TURBO.TPL` | — |
| `RES17` | `Crt` | `1C05` | 1,568 | `TURBO.TPL` | — |
| `SYSTEM` | `System` | `1C67` | 8,928 | `TURBO.TPL` | — |
| `OVL00` | `Wfc` | `023B` | 15,236 | `WFC.PAS` | Telegard `WFCMENU.PAS` (5 hits) |
| `OVL01` | `logon1` | `0246` | 12,175 | `LOGON1.PAS` | Renegade `logon.pas` (6 hits). Telegard `LOGON1.PAS` (12 hits) |
| `OVL02` | `newusers` | `0249` | 3,070 | `NEWUSERS.PAS` | Renegade `newusers.pas` (3 hits). Telegard `NEWUSERS.PAS` (5 hits) |
| `OVL03` | `logon2` | `024C` | 5,949 | `LOGON2.PAS` | Telegard `LOGON2.PAS` (9 hits) |
| `OVL04` | `newvote` | `052F` | 8,243 | `NEWVOTE.PAS` | — |
| `OVL05` | `casino` | `0533` | 8,928 | `CASINO.PAS` | — |
| `OVL06` | `topten` | `0536` | 10,089 | `TOPTEN.PAS` | — |
| `OVL07` | `wall` | `0539` | 981 | `WALL.PAS` | — |
| `OVL08` | `anews` | `053C` | 2,699 | `ANEWS.PAS` | — |
| `OVL09` | `oneliner` | `053F` | 875 | `ONELINER.PAS` | — |
| `OVL10` | `Qwk` | `0542` | 12,111 | `QWK.PAS` | Telegard `ARCHIVE1.PAS` (3 hits) |
| `OVL11` | `AutoMsg` | `067B` | 2,370 | `AUTOMSG.PAS` | Telegard `MAIL9.PAS` (3 hits) |
| `OVL12` | `menus4` | `067E` | 923 | `MENUS4.PAS` | — |
| `OVL13` | `menus3` | `0681` | 1,463 | `MENUS3.PAS` | — |
| `OVL14` | `misc2` | `0684` | 3,918 | `MISC2.PAS` | Telegard `MISC2.PAS` (5 hits) |
| `OVL15` | `file13` | `0687` | 5,694 | `FILE13.PAS` | — |
| `OVL16` | `file12` | `068A` | 9,345 | `FILE12.PAS` | Renegade `file12.pas` (4 hits). Telegard `FILE12.PAS` (8 hits) |
| `OVL17` | `file10` | `068E` | 2,801 | `FILE10.PAS` | — |
| `OVL18` | `file5` | `0691` | 10,662 | `FILE5.PAS` | Renegade `file5.pas` (3 hits). Telegard `FILE5.PAS` (9 hits) |
| `OVL19` | `sysop11` | `0694` | 4,240 | `SYSOP11.PAS` | Renegade `sysop7.pas` (10 hits). Telegard `SYSOP11.PAS` (22 hits) |
| `OVL20` | `sysop10` | `0698` | 2,163 | `SYSOP10.PAS` | Telegard `SYSOP10.PAS` (6 hits) |
| `OVL21` | `sysop9` | `069B` | 14,832 | `SYSOP9.PAS` | Telegard `SYSOP9.PAS` (7 hits) |
| `OVL22` | `sysop8` | `069E` | 17,748 | `SYSOP8.PAS` | Telegard `SYSOP8.PAS` (19 hits) |
| `OVL23` | `sysop7` | `06A1` | 15,615 | `SYSOP7.PAS` | Renegade `sysop7.pas` (4 hits). Telegard `SYSOP7.PAS` (6 hits) |
| `OVL24` | `sysop7m` | `06A4` | 2,380 | `SYSOP7M.PAS` | — |
| `OVL25` | `sysop6` | `06A7` | 8,324 | `SYSOP6.PAS` | Renegade `sysop6.pas` (7 hits). Telegard `SYSOP6.PAS` (8 hits) |
| `OVL26` | `sysop4` | `06AA` | 7,041 | `SYSOP4.PAS` | Renegade `sysop4.pas` (18 hits). Telegard `SYSOP4.PAS` (22 hits) |
| `OVL27` | `sysop2` | `06AD` | 884 | `SYSOP2.PAS` | — |
| `OVL28` | `sysop2z` | `06B0` | 1,120 | `SYSOP2Z.PAS` | — |
| `OVL29` | `sysop2i` | `06B3` | 1,738 | `SYSOP2I.PAS` | Renegade `rg_mcfg.pas` (3 hits). Telegard `SYSOP8.PAS` (3 hits) |
| `OVL30` | `sysop2g` | `06B6` | 4,778 | `SYSOP2G.PAS` | Telegard `SYSOP2G.PAS` (11 hits) |
| `OVL31` | `sysop2f` | `06B9` | 2,416 | `SYSOP2F.PAS` | Renegade `sysop2f.pas` (5 hits). Telegard `SYSOP2F.PAS` (11 hits) |
| `OVL32` | `sysop2fa` | `06BC` | 4,558 | `SYSOP2FA.PAS` | Renegade `sysop2l.pas` (16 hits). Telegard `SYSOP2FA.PAS` (29 hits) |
| `OVL33` | `sysop2e` | `06BF` | 9,644 | `SYSOP2E.PAS` | — |
| `OVL34` | `sysop2d` | `06C2` | 7,416 | `SYSOP2D.PAS` | — |
| `OVL35` | `sysop2c` | `06C5` | 2,146 | `SYSOP2C.PAS` | Telegard `SYSOP2C.PAS` (19 hits) |
| `OVL36` | `sysop2b` | `06C8` | 6,665 | `SYSOP2B.PAS` | Renegade `sysop2a.pas` (17 hits). Telegard `SYSOP2B.PAS` (28 hits) |
| `OVL37` | `sysop3` | `06CB` | 761 | `SYSOP3.PAS` | Renegade `sysop3.pas` (6 hits). Telegard `SYSOP3.PAS` (9 hits) |
| `OVL38` | `sysop2a` | `06CE` | 6,636 | `SYSOP2A.PAS` | Renegade `sysop2b.pas` (12 hits). Telegard `SYSOP2A.PAS` (19 hits) |
| `OVL39` | `sysop1` | `06D1` | 10,702 | `SYSOP1.PAS` | Telegard `SYSOP1.PAS` (7 hits) |
| `OVL40` | `menus2` | `06D4` | 9,652 | `MENUS2.PAS` | — |
| `OVL41` | `RevInit` | `06D9` | 9,578 | `REVINIT.PAS` | Renegade `boot.pas` (8 hits). Telegard `INITP.PAS` (16 hits) |
| `OVL42` | `common1` | `134E` | 14,330 | `COMMON1.PAS` | Renegade `syschat.pas` (3 hits). Telegard `COMMON1.PAS` (15 hits) |
| `OVL43` | `common2` | `1356` | 14,069 | `COMMON2.PAS` | Renegade `common2.pas` (7 hits). Telegard `COMMON2.PAS` (25 hits) |
| `OVL44` | `UEdit` | `135E` | 22,425 | `UEDIT.PAS` | Renegade `sysop3.pas` (3 hits). Telegard `SYSOP3.PAS` (3 hits) |
| `OVL45` | `Misc4` | `1361` | 7,705 | `MISC4.PAS` | Telegard `MISC4.PAS` (6 hits) |
| `OVL46` | `cuser` | `16D3` | 12,387 | `CUSER.PAS` | Renegade `sysop2k.pas` (4 hits). Telegard `CUSER.PAS` (21 hits) |
| `OVL47` | `misc3` | `16D6` | 2,881 | `MISC3.PAS` | Telegard `MISC3.PAS` (3 hits) |
| `OVL48` | `misc1` | `16D9` | 10,861 | `MISC1.PAS` | Renegade `timebank.pas` (3 hits). Telegard `MISC1.PAS` (7 hits) |
| `OVL49` | `Msg0` | `16DE` | 5,428 | `MSG0.PAS` | — |
| `OVL50` | `FSE` | `16E3` | 11,275 | `FSE.PAS` | — |
| `OVL51` | `file8` | `16E6` | 5,508 | `FILE8.PAS` | Telegard `FILE8.PAS` (8 hits) |
| `OVL52` | `file6` | `16E9` | 9,542 | `FILE6.PAS` | Renegade `file6.pas` (5 hits). Telegard `FILE6.PAS` (6 hits) |
| `OVL53` | `file1` | `16EF` | 22,078 | `FILE1.PAS` | Renegade `file1.pas` (11 hits). Telegard `FILE1.PAS` (14 hits) |
| `OVL54` | `Archive` | `16F6` | 26,454 | `ARCHIVE.PAS` | Renegade `archive2.pas` (5 hits). Telegard `ARCHIVE2.PAS` (12 hits) |
| `OVL55` | `NewFile1` | `16FC` | 23,293 | `NEWFILE1.PAS` | Renegade `file10.pas` (3 hits). Telegard `FILE9.PAS` (3 hits) |
| `OVL56` | `NewFile2` | `1702` | 10,854 | `NEWFILE2.PAS` | — |
| `OVL57` | `miscx` | `1705` | 6,389 | `MISCX.PAS` | Renegade `maint.pas` (4 hits). Telegard `MISCX.PAS` (19 hits) |
| `OVL58` | `lottery` | `1709` | 15,538 | `LOTTERY.PAS` | — |
| `OVL59` | `file11` | `17C1` | 2,422 | `FILE11.PAS` | Renegade `file11.pas` (3 hits). Telegard `FILE11.PAS` (3 hits) |
| `OVL60` | `file9` | `17C5` | 2,689 | `FILE9.PAS` | — |
| `OVL61` | `Msg1` | `17C9` | 20,031 | `MSG1.PAS` | Telegard `MAIL3.PAS` (3 hits) |
| `OVL62` | `Msg2` | `17CD` | 3,544 | `MSG2.PAS` | Telegard `MAIL9.PAS` (5 hits) |
| `OVL63` | `Emulate` | `1809` | 2,796 | `EMULATE.PAS` | — |
| `OVL64` | `file7` | `180C` | 1,843 | `FILE7.PAS` | — |
| `OVL65` | `file2` | `180F` | 1,180 | `FILE2.PAS` | — |
| `OVL66` | `doors` | `1812` | 10,938 | `DOORS.PAS` | Renegade `doors.pas` (17 hits). Telegard `DOORS.PAS` (23 hits) |
| `OVL67` | `execbat` | `1815` | 2,296 | `EXECBAT.PAS` | — |
| `OVL68` | `file0` | `1819` | 8,064 | `FILE0.PAS` | — |
| `OVL69` | `common3` | `1822` | 4,461 | `COMMON3.PAS` | — |
| `OVL70` | `timejunk` | `1AAC` | 1,497 | `TIMEJUNK.PAS` | — |
| `OVL71` | `myio` | `1B34` | 4,635 | `MYIO.PAS` | I/O overlay with an initialization entry |

## Linked objects and porting inputs

| Object | Bytes | Linked by | Matching source inputs |
| --- | ---: | --- | --- |
| `FASTOUT.OBJ` | 1,134 | `TPANSI` | `FASTOUT.ASM` ships with the donor. The object handles console/video helpers. |
| `TMPCOM.OBJ` | 716 | `TMPCOM` | `TMPCOM.ASM` ships with the donor. The Pascal wrapper credits Wayne E. Conrad’s public-domain serial driver. |
| `SPAWNP.OBJ` | 3,579 | `EXECFUNC` | The donor provides Thomas Wagner’s public-domain Pascal wrapper and the compiled object. The matching `SPAWN.ASM` revision remains unidentified. |

Both Revelation donors contain the same three objects. The Lora BBS 2.41
archive has a related Thomas Wagner `SPAWN.ASM` v3.2 with three extra
redirection arguments to `DO_SPAWN`. This build uses the five-argument
interface declared by `EXECFUNC.PAS`.

The DOS exact rebuild has every required input, including the Pascal include
files `FUNC.PAS`, `LCBBS.PAS`, `ON.PAS`, `REGCODE.PAS`, `STRUCT.INC`,
and `CODEINFO.INC`. The compiler supplies the five RTL units. The build
requires the three shipped object files and no third-party TPU.

## Verification

Run from the project root with the Exhume checkout and the configured
compiler available.

```sh
export EXHUME_CONFIG="$PWD/exhume.toml"
export PYTHONDONTWRITEBYTECODE=1
tools=<workspace>/tools
python3 "$tools/gate.py" exact
cmp original/REVELATE.EXE build/tp/rebuild/REVELATE.EXE
cmp original/REVELATE.OVR build/tp/rebuild/REVELATE.OVR
python3 "$tools/gate.py" check --all --fail-test
```

`gate.py exact` printed `EXACT REBUILD MATCHES` and exited 0. Both raw
`cmp` checks exited 0. As a negative control, an exact comparison against a
scratch copy with one entry-point opcode changed exited 1 and reported
`+000EB2: orig=65 rebuilt=9A`.

`gate.py check --all --fail-test` exited 1. All 87 standalone Pass A compiles
completed, but Pass B’s padding generator interpreted a line-leading `var`
formal parameter in `FILE6.PAS` as a declaration block. Every Pass B compile
reported `FILE6.PAS(25): Error 54: OF expected.` The gate then printed
`tpgate: --fail-test requires at least one freshly matched routine (pass --all)`.
`match.py UNC -v` reproduced the same failure. Unit status in `matched.txt`
is based on the exact linked rebuild.

## Next batches

1. Fix Exhume’s padding parser to recognize unit-scope `var` declarations,
   using the multiline `figuresucc` signature in `FILE6.PAS` as a regression
   fixture. Validate the separate matcher first on `UNC`, `BASICCON` and
   `MENUS3`, then expand to the complete two-pass gate.
2. For an assembly-from-source build, verify the supplied `FASTOUT.ASM` and
   `TMPCOM.ASM` with TASM and locate the five-argument `SPAWN.ASM` revision.
   For a host port, start with the three object boundaries, then replace the
   DOS overlay and DESQview integration.
