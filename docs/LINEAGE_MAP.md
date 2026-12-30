# Revelation BBS v0.96b4 — Lineage Donor Map

This pre-rebuild survey uses scaffold IDs and string hits. The [verified unit map](UNIT_MAP.md) records the exact build and names all 92 units.

## Donor Source Corpus
- **rev96**: `<bbs-lineage>/src_work/REVELATION__rev96src` — top directives: `{$A+,B+,E+,F+,I+,L+,N-,O+,R-,S+,V-}` (62), `{$I-}` (7), `{$I+}` (5), `{$A+,B+,E+,F+,G+,I+,L+,N-,O+,R-,S+,V-}` (5), `{$A+,B-,E+,F+,I+,L-,N-,O+,R-,S+,V-}` (4)
- **rev994**: `<bbs-lineage>/src_work/REVELATION__src994s5` — top directives: `{$A+,B+,E+,F+,I+,L+,N-,O+,R-,S+,V-}` (62), `{$I-}` (12), `{$I+}` (10), `{$A+,B+,E+,F+,G+,I+,L+,N-,O+,R-,S+,V-}` (5), `{$A+,B-,E+,F+,I+,L-,N-,O+,R-,S+,V-}` (5)
- **rgy2k**: `<bbs-lineage>/src_work/RENEGADE__rgy2ksrc` — top directives: `{$A+,B-,D-,E-,F+,I-,L-,N-,O+,R-,S+,V-}` (78), `{$A+,B-,D-,E-,F+,I-,L-,N-,O+,R-,S-,V-}` (4), `{$A-,B-,D-,E-,F+,G+,I-,L-,N-,O+,P+,Q-,R-,S-,T-,V-,X+}` (2), `{$A+,B-,D-,E-,F+,I-,L-,N-,O-,R-,S-,V-}` (1), `{$A+,B-,D-,E-,F+,I-,L-,N-,O+,R-,S-,V-,X-}` (1)
- **tg25**: `<bbs-lineage>/src_work/TELEGARD__tg25` — top directives: none

## Resident & Main Program Units (9/19 with donor hits)

| Unit | Size | Strs | Suggested | Top Donor Units (hits / score) |
|------|-----:|-----:|-----------|--------------------------------|
| `REVELATE` | 9,136 | 28 | `REVELATE` | `rev96:REVELATION__rev96src/REVELATE.PAS` (16 / 180.48), `rev994:REVELATION__src994s5/REVELATE.PAS` (12 / 159.63), `rev96:REVELATION__rev96src/MENUS.PAS` (3 / 16.18) |
| `RES00` | 128 | 0 | `—` | — |
| `RES01` | 11,104 | 62 | `MENUS` | `rev96:REVELATION__rev96src/MENUS.PAS` (54 / 441.4), `rev994:REVELATION__src994s5/MENUS.PAS` (22 / 253.44), `rev994:REVELATION__src994s5/TEMP.PAS` (17 / 181.35) |
| `RES02` | 672 | 1 | `—` | `rev96:REVELATION__rev96src/CONF.PAS` (1 / 6.13) |
| `RES03` | 288 | 0 | `—` | — |
| `RES04` | 4,672 | 35 | `RUMORS` | `rev96:REVELATION__rev96src/RUMORS.PAS` (33 / 187.36), `rev994:REVELATION__src994s5/RUMORS.PAS` (2 / 9.5), `rev96:REVELATION__rev96src/AUTOMSG.PAS` (1 / 5.21) |
| `RES05` | 50,976 | 51 | `COMMON` | `rev96:REVELATION__rev96src/COMMON.PAS` (39 / 313.56), `rev994:REVELATION__src994s5/COMMON.PAS` (23 / 206.93), `rgy2k:RENEGADE__rgy2ksrc/common.pas` (4 / 28.94) |
| `RES06` | 14,048 | 44 | `UCONFIG` | `rev96:REVELATION__rev96src/UCONFIG.PAS` (44 / 285.92), `rev994:REVELATION__src994s5/UCONFIG.PAS` (11 / 91.97), `rev994:REVELATION__src994s5/INITREV.PAS` (1 / 8.16) |
| `RES07` | 2,896 | 4 | `MMODEM` | `rev96:REVELATION__rev96src/MMODEM.PAS` (4 / 44.37), `rev994:REVELATION__src994s5/MMODEM.PAS` (4 / 44.37), `rgy2k:RENEGADE__rgy2ksrc/common.pas` (1 / 12.92) |
| `RES08` | 896 | 12 | `CFGLISTS` | `rev96:REVELATION__rev96src/CFGLISTS.PAS` (12 / 64.39) |
| `RES09` | 5,536 | 2 | `—` | `rev96:REVELATION__rev96src/EXECFUNC.PAS` (2 / 12.86), `rev994:REVELATION__src994s5/EXECFUNC.PAS` (2 / 12.86), `rev96:REVELATION__rev96src/COMPILE.PAS` (1 / 4.27) |
| `RES10` | 3,088 | 1 | `—` | — |
| `RES11` | 1,680 | 0 | `—` | — |
| `RES12` | 2,064 | 0 | `—` | — |
| `RES13` | 64 | 0 | `—` | — |
| `RES14` | 112 | 0 | `—` | — |
| `RES15` | 1,872 | 0 | `—` | — |
| `RES16` | 1,280 | 0 | `—` | — |
| `RES17` | 1,568 | 0 | `—` | — |

## FBOV Overlay Units (66/72 with donor hits)

| Unit | Size | Strs | Suggested | Top Donor Units (hits / score) |
|------|-----:|-----:|-----------|--------------------------------|
| `OVL00` | 15,236 | 59 | `WFC` | `rev96:REVELATION__rev96src/WFC.PAS` (54 / 715.17), `rev994:REVELATION__src994s5/WFC.PAS` (52 / 688.34), `rev96:REVELATION__rev96src/COMMON1.PAS` (2 / 12.83) |
| `OVL01` | 12,175 | 69 | `LOGON1` | `rev96:REVELATION__rev96src/LOGON1.PAS` (60 / 439.41), `rev994:REVELATION__src994s5/LOGON1.PAS` (22 / 212.14), `rgy2k:RENEGADE__rgy2ksrc/logon.pas` (6 / 46.56) |
| `OVL02` | 3,070 | 25 | `NEWUSERS` | `rev96:REVELATION__rev96src/NEWUSERS.PAS` (25 / 153.5), `rev994:REVELATION__src994s5/NEWUSERS.PAS` (15 / 84.51), `rgy2k:RENEGADE__rgy2ksrc/newusers.pas` (3 / 15.44) |
| `OVL03` | 5,949 | 30 | `LOGON2` | `rev96:REVELATION__rev96src/LOGON2.PAS` (26 / 174.23), `rev994:REVELATION__src994s5/LOGON2.PAS` (12 / 104.53), `rgy2k:RENEGADE__rgy2ksrc/boot.pas` (2 / 11.95) |
| `OVL04` | 8,243 | 37 | `NEWVOTE` | `rev96:REVELATION__rev96src/NEWVOTE.PAS` (37 / 216.59), `rev994:REVELATION__src994s5/NEWVOTE.PAS` (6 / 49.73), `rev994:REVELATION__src994s5/INITREV.PAS` (3 / 17.47) |
| `OVL05` | 8,928 | 71 | `CASINO` | `rev96:REVELATION__rev96src/CASINO.PAS` (69 / 419.0), `rev994:REVELATION__src994s5/CASINO.PAS` (5 / 47.97) |
| `OVL06` | 10,089 | 52 | `TOPTEN` | `rev96:REVELATION__rev96src/TOPTEN.PAS` (44 / 248.48), `rev994:REVELATION__src994s5/TOPTEN.PAS` (2 / 10.07), `rev96:REVELATION__rev96src/LOTTERY.PAS` (1 / 4.34) |
| `OVL07` | 981 | 7 | `WALL` | `rev96:REVELATION__rev96src/WALL.PAS` (7 / 35.63), `rev994:REVELATION__src994s5/WALL.PAS` (1 / 5.73) |
| `OVL08` | 2,699 | 14 | `ANEWS` | `rev96:REVELATION__rev96src/ANEWS.PAS` (13 / 79.58), `rev994:REVELATION__src994s5/ANEWS.PAS` (2 / 12.89) |
| `OVL09` | 875 | 7 | `ONELINER` | `rev96:REVELATION__rev96src/ONELINER.PAS` (7 / 43.09), `rev994:REVELATION__src994s5/ONELINER.PAS` (1 / 8.59) |
| `OVL10` | 12,111 | 53 | `QWK` | `rev96:REVELATION__rev96src/QWK.PAS` (50 / 391.26), `rev994:REVELATION__src994s5/QWK.PAS` (32 / 292.22), `rev96:REVELATION__rev96src/ARCHIVE.PAS` (3 / 32.79) |
| `OVL11` | 2,370 | 22 | `AUTOMSG` | `rev96:REVELATION__rev96src/AUTOMSG.PAS` (21 / 136.37), `rev994:REVELATION__src994s5/AUTOMSG.PAS` (5 / 47.44), `rgy2k:RENEGADE__rgy2ksrc/automsg.pas` (2 / 18.81) |
| `OVL12` | 923 | 12 | `MENUS4` | `rev96:REVELATION__rev96src/MENUS4.PAS` (11 / 134.43), `rev994:REVELATION__src994s5/MENUS4.PAS` (6 / 105.3), `rev96:REVELATION__rev96src/COMMON2.PAS` (1 / 8.9) |
| `OVL13` | 1,463 | 0 | `—` | — |
| `OVL14` | 3,918 | 29 | `MISC2` | `rev96:REVELATION__rev96src/MISC2.PAS` (20 / 129.79), `rev994:REVELATION__src994s5/MISC2.PAS` (5 / 40.09), `rgy2k:RENEGADE__rgy2ksrc/bulletin.pas` (2 / 16.32) |
| `OVL15` | 5,694 | 14 | `FILE13` | `rev96:REVELATION__rev96src/FILE13.PAS` (13 / 71.29) |
| `OVL16` | 9,345 | 65 | `FILE12` | `rev96:REVELATION__rev96src/FILE12.PAS` (65 / 431.67), `rev994:REVELATION__src994s5/FILE12.PAS` (14 / 152.13), `rev994:REVELATION__src994s5/FILE6.PAS` (8 / 100.59) |
| `OVL17` | 2,801 | 19 | `FILE10` | `rev96:REVELATION__rev96src/FILE10.PAS` (19 / 122.26), `rev994:REVELATION__src994s5/FILE10.PAS` (1 / 22.91), `rev96:REVELATION__rev96src/FILE5.PAS` (1 / 4.3) |
| `OVL18` | 10,662 | 54 | `FILE5` | `rev96:REVELATION__rev96src/FILE5.PAS` (46 / 261.15), `rev994:REVELATION__src994s5/FILE5.PAS` (9 / 46.23), `rev96:REVELATION__rev96src/FILE1.PAS` (3 / 16.67) |
| `OVL19` | 4,240 | 26 | `SYSOP11` | `rev96:REVELATION__rev96src/SYSOP11.PAS` (23 / 255.5), `rev994:REVELATION__src994s5/SYSOP11.PAS` (23 / 255.5), `rgy2k:RENEGADE__rgy2ksrc/sysop7.pas` (10 / 94.29) |
| `OVL20` | 2,163 | 12 | `SYSOP10` | `rev96:REVELATION__rev96src/SYSOP10.PAS` (12 / 159.05), `rev994:REVELATION__src994s5/SYSOP10.PAS` (12 / 159.05), `rev994:REVELATION__src994s5/INITREV.PAS` (3 / 23.89) |
| `OVL21` | 14,832 | 88 | `SYSOP9` | `rev96:REVELATION__rev96src/SYSOP9.PAS` (78 / 1340.87), `rev994:REVELATION__src994s5/SYSOP9.PAS` (78 / 1340.87), `rev96:REVELATION__rev96src/SYSOP8.PAS` (16 / 193.14) |
| `OVL22` | 17,748 | 118 | `SYSOP8` | `rev96:REVELATION__rev96src/SYSOP8.PAS` (96 / 1378.43), `rev994:REVELATION__src994s5/SYSOP8.PAS` (96 / 1378.43), `rev96:REVELATION__rev96src/SYSOP9.PAS` (18 / 219.22) |
| `OVL23` | 15,615 | 106 | `SYSOP7` | `rev96:REVELATION__rev96src/SYSOP7.PAS` (86 / 1490.9), `rev994:REVELATION__src994s5/SYSOP7.PAS` (86 / 1490.9), `rgy2k:RENEGADE__rgy2ksrc/sysop7.pas` (4 / 24.93) |
| `OVL24` | 2,380 | 21 | `SYSOP7M` | `rev96:REVELATION__rev96src/SYSOP7M.PAS` (21 / 333.45), `rev994:REVELATION__src994s5/SYSOP7M.PAS` (19 / 294.36), `rev96:REVELATION__rev96src/SYSOP8.PAS` (2 / 29.91) |
| `OVL25` | 8,324 | 57 | `SYSOP6` | `rev96:REVELATION__rev96src/SYSOP6.PAS` (47 / 744.11), `rev994:REVELATION__src994s5/SYSOP6.PAS` (45 / 711.14), `rgy2k:RENEGADE__rgy2ksrc/sysop6.pas` (7 / 45.09) |
| `OVL26` | 7,041 | 25 | `SYSOP4` | `rev96:REVELATION__rev96src/SYSOP4.PAS` (22 / 205.38), `rev994:REVELATION__src994s5/SYSOP4.PAS` (22 / 205.38), `rgy2k:RENEGADE__rgy2ksrc/sysop4.pas` (18 / 139.86) |
| `OVL27` | 884 | 10 | `SYSOP2` | `rev96:REVELATION__rev96src/SYSOP2.PAS` (10 / 183.28), `rev994:REVELATION__src994s5/SYSOP2.PAS` (10 / 183.28) |
| `OVL28` | 1,120 | 4 | `SYSOP2Z` | `rev96:REVELATION__rev96src/SYSOP2Z.PAS` (4 / 57.99), `rev994:REVELATION__src994s5/SYSOP2Z.PAS` (4 / 57.99) |
| `OVL29` | 1,738 | 18 | `SYSOP2I` | `rev96:REVELATION__rev96src/SYSOP2I.PAS` (17 / 207.52), `rev994:REVELATION__src994s5/SYSOP2I.PAS` (17 / 207.52), `rgy2k:RENEGADE__rgy2ksrc/rg_mcfg.pas` (3 / 22.85) |
| `OVL30` | 4,778 | 23 | `SYSOP2G` | `rev96:REVELATION__rev96src/SYSOP2G.PAS` (21 / 322.59), `rev994:REVELATION__src994s5/SYSOP2G.PAS` (21 / 322.59), `rgy2k:RENEGADE__rgy2ksrc/sysop2g.pas` (1 / 21.76) |
| `OVL31` | 2,416 | 25 | `SYSOP2F` | `rev96:REVELATION__rev96src/SYSOP2F.PAS` (24 / 392.68), `rev994:REVELATION__src994s5/SYSOP2F.PAS` (15 / 187.22), `rgy2k:RENEGADE__rgy2ksrc/sysop2f.pas` (5 / 48.99) |
| `OVL32` | 4,558 | 40 | `SYSOP2FA` | `rev96:REVELATION__rev96src/SYSOP2FA.PAS` (38 / 509.92), `rev994:REVELATION__src994s5/SYSOP2FA.PAS` (32 / 418.7), `rgy2k:RENEGADE__rgy2ksrc/sysop2l.pas` (16 / 168.13) |
| `OVL33` | 9,644 | 0 | `—` | — |
| `OVL34` | 7,416 | 0 | `—` | — |
| `OVL35` | 2,146 | 21 | `SYSOP2C` | `rev96:REVELATION__rev96src/SYSOP2C.PAS` (20 / 323.22), `rev994:REVELATION__src994s5/SYSOP2C.PAS` (19 / 305.59), `rev96:REVELATION__rev96src/SYSOP1.PAS` (1 / 4.19) |
| `OVL36` | 6,665 | 77 | `SYSOP2B` | `rev96:REVELATION__rev96src/SYSOP2B.PAS` (66 / 955.37), `rev994:REVELATION__src994s5/SYSOP2B.PAS` (65 / 930.83), `rgy2k:RENEGADE__rgy2ksrc/sysop2a.pas` (17 / 160.95) |
| `OVL37` | 761 | 15 | `SYSOP3` | `rev96:REVELATION__rev96src/SYSOP3.PAS` (9 / 142.04), `rev994:REVELATION__src994s5/SYSOP3.PAS` (9 / 142.04), `rgy2k:RENEGADE__rgy2ksrc/sysop3.pas` (6 / 90.5) |
| `OVL38` | 6,636 | 59 | `SYSOP2A` | `rev96:REVELATION__rev96src/SYSOP2A.PAS` (38 / 565.01), `rev994:REVELATION__src994s5/SYSOP2A.PAS` (38 / 565.01), `rgy2k:RENEGADE__rgy2ksrc/sysop2b.pas` (12 / 103.35) |
| `OVL39` | 10,702 | 74 | `SYSOP1` | `rev96:REVELATION__rev96src/SYSOP1.PAS` (70 / 1200.57), `rev994:REVELATION__src994s5/SYSOP1.PAS` (62 / 1006.62), `rev96:REVELATION__rev96src/SYSOP9.PAS` (4 / 46.96) |
| `OVL40` | 9,652 | 16 | `MENUS2` | `rev96:REVELATION__rev96src/MENUS2.PAS` (14 / 78.73), `rev994:REVELATION__src994s5/MENUS2.PAS` (2 / 8.2), `rgy2k:RENEGADE__rgy2ksrc/menus2.pas` (2 / 8.2) |
| `OVL41` | 9,578 | 53 | `REVINIT` | `rev96:REVELATION__rev96src/REVINIT.PAS` (47 / 530.69), `rev994:REVELATION__src994s5/REVINIT.PAS` (41 / 462.22), `rgy2k:RENEGADE__rgy2ksrc/boot.pas` (8 / 101.64) |
| `OVL42` | 14,330 | 46 | `COMMON1` | `rev96:REVELATION__rev96src/COMMON1.PAS` (43 / 425.62), `rev994:REVELATION__src994s5/COMMON1.PAS` (31 / 353.92), `rgy2k:RENEGADE__rgy2ksrc/syschat.pas` (3 / 33.32) |
| `OVL43` | 14,069 | 41 | `COMMON2` | `rev96:REVELATION__rev96src/COMMON2.PAS` (33 / 365.67), `rev994:REVELATION__src994s5/COMMON2.PAS` (26 / 325.04), `rgy2k:RENEGADE__rgy2ksrc/common2.pas` (7 / 89.08) |
| `OVL44` | 22,425 | 50 | `UEDIT` | `rev96:REVELATION__rev96src/UEDIT.PAS` (47 / 303.19), `rev994:REVELATION__src994s5/UEDIT.PAS` (14 / 113.0), `rgy2k:RENEGADE__rgy2ksrc/sysop3.pas` (3 / 32.73) |
| `OVL45` | 7,705 | 24 | `MISC4` | `rev96:REVELATION__rev96src/MISC4.PAS` (24 / 201.57), `rev994:REVELATION__src994s5/MISC4.PAS` (7 / 101.91), `rgy2k:RENEGADE__rgy2ksrc/script.pas` (1 / 8.84) |
| `OVL46` | 12,387 | 97 | `CUSER` | `rev96:REVELATION__rev96src/CUSER.PAS` (90 / 555.79), `rev994:REVELATION__src994s5/CUSER.PAS` (24 / 191.65), `rgy2k:RENEGADE__rgy2ksrc/sysop2k.pas` (4 / 19.04) |
| `OVL47` | 2,881 | 25 | `MISC3` | `rev96:REVELATION__rev96src/MISC3.PAS` (24 / 154.2), `rev994:REVELATION__src994s5/MISC3.PAS` (5 / 42.28), `rev96:REVELATION__rev96src/COMMON2.PAS` (2 / 26.53) |
| `OVL48` | 10,861 | 65 | `MISC1` | `rev96:REVELATION__rev96src/MISC1.PAS` (62 / 401.88), `rev994:REVELATION__src994s5/MISC1.PAS` (9 / 73.0), `rgy2k:RENEGADE__rgy2ksrc/timebank.pas` (3 / 29.29) |
| `OVL49` | 5,428 | 20 | `MSG0` | `rev96:REVELATION__rev96src/MSG0.PAS` (17 / 95.48), `rev994:REVELATION__src994s5/MSG0.PAS` (4 / 18.05), `rev96:REVELATION__rev96src/QWK.PAS` (2 / 8.41) |
| `OVL50` | 11,275 | 14 | `FSE` | `rev96:REVELATION__rev96src/FSE.PAS` (12 / 60.01), `rev994:REVELATION__src994s5/FSE.PAS` (3 / 14.78), `rev96:REVELATION__rev96src/MSG0.PAS` (1 / 3.32) |
| `OVL51` | 5,508 | 26 | `FILE8` | `rev96:REVELATION__rev96src/FILE8.PAS` (26 / 232.73), `rev994:REVELATION__src994s5/FILE8.PAS` (11 / 149.63), `rev96:REVELATION__rev96src/FILE12.PAS` (2 / 9.51) |
| `OVL52` | 9,542 | 41 | `FILE6` | `rev96:REVELATION__rev96src/FILE6.PAS` (39 / 219.18), `rev994:REVELATION__src994s5/FILE6.PAS` (10 / 71.41), `rev96:REVELATION__rev96src/FILE12.PAS` (7 / 34.31) |
| `OVL53` | 22,078 | 115 | `FILE1` | `rev96:REVELATION__rev96src/FILE1.PAS` (113 / 749.14), `rev994:REVELATION__src994s5/FILE1.PAS` (20 / 209.57), `rgy2k:RENEGADE__rgy2ksrc/file1.pas` (11 / 103.85) |
| `OVL54` | 26,454 | 125 | `ARCHIVE` | `rev96:REVELATION__rev96src/ARCHIVE.PAS` (117 / 837.2), `rev994:REVELATION__src994s5/ARCHIVE.PAS` (21 / 255.05), `rgy2k:RENEGADE__rgy2ksrc/archive2.pas` (5 / 44.52) |
| `OVL55` | 23,293 | 96 | `NEWFILE1` | `rev96:REVELATION__rev96src/NEWFILE1.PAS` (80 / 493.6), `rev994:REVELATION__src994s5/NEWFILE1.PAS` (10 / 91.15), `rgy2k:RENEGADE__rgy2ksrc/file10.pas` (3 / 23.12) |
| `OVL56` | 10,854 | 54 | `NEWFILE2` | `rev96:REVELATION__rev96src/NEWFILE2.PAS` (51 / 307.92), `rev994:REVELATION__src994s5/NEWFILE2.PAS` (5 / 32.71), `rev96:REVELATION__rev96src/FILE0.PAS` (1 / 6.22) |
| `OVL57` | 6,389 | 32 | `MISCX` | `rev96:REVELATION__rev96src/MISCX.PAS` (30 / 377.73), `rev994:REVELATION__src994s5/MISCX.PAS` (24 / 325.6), `rgy2k:RENEGADE__rgy2ksrc/maint.pas` (4 / 22.53) |
| `OVL58` | 15,538 | 57 | `LOTTERY` | `rev96:REVELATION__rev96src/LOTTERY.PAS` (51 / 279.24), `rev994:REVELATION__src994s5/LOTTERY.PAS` (7 / 59.23), `rev994:REVELATION__src994s5/INITREV.PAS` (1 / 21.76) |
| `OVL59` | 2,422 | 16 | `FILE11` | `rev96:REVELATION__rev96src/FILE11.PAS` (16 / 133.36), `rev994:REVELATION__src994s5/FILE11.PAS` (7 / 80.46), `rgy2k:RENEGADE__rgy2ksrc/file11.pas` (3 / 35.36) |
| `OVL60` | 2,689 | 11 | `FILE9` | `rev96:REVELATION__rev96src/FILE9.PAS` (10 / 56.73) |
| `OVL61` | 20,031 | 87 | `MSG1` | `rev96:REVELATION__rev96src/MSG1.PAS` (75 / 470.83), `rev994:REVELATION__src994s5/MSG1.PAS` (9 / 81.25), `rev994:REVELATION__src994s5/QWK.PAS` (2 / 11.75) |
| `OVL62` | 3,544 | 15 | `MSG2` | `rev96:REVELATION__rev96src/MSG2.PAS` (15 / 121.26), `rev994:REVELATION__src994s5/MSG2.PAS` (5 / 63.0) |
| `OVL63` | 2,796 | 51 | `EMULATE` | `rev96:REVELATION__rev96src/EMULATE.PAS` (43 / 241.48) |
| `OVL64` | 1,843 | 10 | `FILE7` | `rev96:REVELATION__rev96src/FILE7.PAS` (10 / 56.58), `rev96:REVELATION__rev96src/FILE1.PAS` (1 / 5.22), `rev96:REVELATION__rev96src/FILE5.PAS` (1 / 5.22) |
| `OVL65` | 1,180 | 0 | `—` | — |
| `OVL66` | 10,938 | 30 | `DOORS` | `rev96:REVELATION__rev96src/DOORS.PAS` (28 / 253.59), `rev994:REVELATION__src994s5/DOORS.PAS` (25 / 235.96), `rgy2k:RENEGADE__rgy2ksrc/doors.pas` (17 / 101.37) |
| `OVL67` | 2,296 | 2 | `—` | `rev96:REVELATION__rev96src/EXECBAT.PAS` (2 / 12.17), `rev994:REVELATION__src994s5/EXECBAT.PAS` (2 / 12.17) |
| `OVL68` | 8,064 | 28 | `FILE0` | `rev96:REVELATION__rev96src/FILE0.PAS` (28 / 191.2), `rev994:REVELATION__src994s5/FILE0.PAS` (3 / 46.31), `rev96:REVELATION__rev96src/NEWFILE2.PAS` (1 / 6.22) |
| `OVL69` | 4,461 | 3 | `—` | `rev96:REVELATION__rev96src/COMMON3.PAS` (2 / 11.57), `rev96:REVELATION__rev96src/COMMON.PAS` (1 / 5.44), `rev96:REVELATION__rev96src/UEDIT.PAS` (1 / 5.44) |
| `OVL70` | 1,497 | 0 | `—` | — |
| `OVL71` | 4,635 | 0 | `—` | — |

## Top Routine Anchors (for Direct Drop-In & Diff)

### `REVELATE` (program, 9,136 B) → suggested `REVELATE`
- `rev96:REVELATION__rev96src/REVELATE.PAS:L142-565` **`MenuExec`** (12 hits) — `Critical error: Overlay manager erro`; `BBS - Exiting with ERRORLEVEL`
- `rev994:REVELATION__src994s5/REVELATE.PAS:L143-507` **`MenuExec`** (9 hits) — `Critical error: Overlay manager erro`; `BBS - Exiting with ERRORLEVEL`
- `rev96:REVELATION__rev96src/REVELATE.PAS:L57-141` **`ErrorHandle`** (4 hits) — `Heap Memory Free At This Time:`; `(Check ERROR.LOG)`
- `rev994:REVELATION__src994s5/REVELATE.PAS:L58-142` **`ErrorHandle`** (3 hits) — `Heap Memory Free At This Time:`; `(Check ERROR.LOG)`
- `rev96:REVELATION__rev96src/MENUS.PAS:L417-789` **`semicmd`** (2 hits) — `REVMAIL PACK`; `FIRSTCMD`
- `rev994:REVELATION__src994s5/MENUS.PAS:L414-831` **`semicmd`** (2 hits) — `REVMAIL PACK`; `FIRSTCMD`

### `RES01` (resident, 11,104 B) → suggested `MENUS`
- `rev96:REVELATION__rev96src/MENUS.PAS:L417-789` **`semicmd`** (41 hits) — `* Receiving File Request List To Be `; `* System configuration modification`
- `rev994:REVELATION__src994s5/MENUS.PAS:L414-831` **`semicmd`** (22 hits) — `* Receiving File Request List To Be `; `* System configuration modification`
- `rev994:REVELATION__src994s5/TEMP.PAS:L291-551` **`semicmd`** (17 hits) — `* System configuration modification`; `Invalid command : Cmdkeys "`
- `rgy2k:RENEGADE__rgy2ksrc/menus.pas:L431-797` **`semicmd`** (9 hits) — `* Message base edit`; `* Protocol editor`
- `rev96:REVELATION__rev96src/MENUS.PAS:L227-323` **`mainmenuhandle`** (6 hits) — `MNUPAGEM`; `MNUPAGEH`
- `rev96:REVELATION__rev96src/MENUS.PAS:L362-406` **`domenuexec`** (6 hits) — `MNUNCR20`; `NDAVL4PG`

### `RES04` (resident, 4,672 B) → suggested `RUMORS`
- `rev96:REVELATION__rev96src/RUMORS.PAS:L75-133` **`Rumor_Add`** (11 hits) — `RURCRE20`; `RUNOTSAV`
- `rev96:REVELATION__rev96src/RUMORS.PAS:L134-218` **`Rumor_List`** (11 hits) — `Anonymous`; `RUVWPT20`
- `rev96:REVELATION__rev96src/RUMORS.PAS:L221-326` **`DeleteIt`** (10 hits) — `RUDELHDR`; `RUAFDL20`
- `rev96:REVELATION__rev96src/RUMORS.PAS:L36-74` **`Rumor_View`** (3 hits) — `RUNOR20`; `RURUMOR`
- `rev994:REVELATION__src994s5/RUMORS.PAS:L148-241` **`Rumor_List`** (2 hits) — `Anonymous`; `Anon [`

### `RES05` (resident, 50,976 B) → suggested `COMMON`
- `rev96:REVELATION__rev96src/COMMON.PAS:L976-1002` **`exitproc`** (3 hits) — `No Rumors Exist!  Go make one!`; `Press "R" to make a Rumor!`
- `rev994:REVELATION__src994s5/COMMON.PAS:L964-989` **`exitproc`** (3 hits) — `No Rumors Exist!  Go make one!`; `Press "R" to make a Rumor!`
- `rev96:REVELATION__rev96src/COMMON.PAS:L2189-2304` **`controlcode`** (2 hits) — `Error Reading Last Caller File`; `LASTCALL.DAT`
- `rev994:REVELATION__src994s5/COMMON.PAS:L2177-2292` **`controlcode`** (2 hits) — `Error Reading Last Caller File`; `LASTCALL.DAT`
- `rev96:REVELATION__rev96src/COMMON.PAS:L1084-1163` **`registered`** (3 hits) — `Registered SysOp:`; `Registered BBS  :`
- `rev994:REVELATION__src994s5/COMMON.PAS:L1071-1146` **`registered`** (3 hits) — `Registered SysOp:`; `Registered BBS  :`

### `RES06` (resident, 14,048 B) → suggested `UCONFIG`
- `rev96:REVELATION__rev96src/UCONFIG.PAS:L126-315` **`DoYN`** (20 hits) — `000-000-0000`; `New User [`
- `rev96:REVELATION__rev96src/UCONFIG.PAS:L679-794` **`drawcfg`** (10 hits) — `Mailbox Status / Mail Forwarding`; `Configuration Options`
- `rev96:REVELATION__rev96src/UCONFIG.PAS:L329-486` **`DoYN`** (14 hits) — `UCFNEWQ6`; `UCFNEWQ8`
- `rev96:REVELATION__rev96src/UCONFIG.PAS:L563-677` **`toggleopt`** (8 hits) — `UCFERROR`; `UCFCLOSD`
- `rev994:REVELATION__src994s5/UCONFIG.PAS:L146-339` **`DoYN`** (6 hits) — `000-000-0000`; `New User [`
- `rev994:REVELATION__src994s5/UCONFIG.PAS:L707-822` **`drawcfg`** (2 hits) — `Mailbox Status / Mail Forwarding`; `Configuration Options`

### `RES07` (resident, 2,896 B) → suggested `MMODEM`
- `rev96:REVELATION__rev96src/MMODEM.PAS:L103-125` **`addbbsmessage`** (2 hits) — `WFC Menu Log`; `REVELATE.LOG`
- `rev994:REVELATION__src994s5/MMODEM.PAS:L103-125` **`addbbsmessage`** (2 hits) — `WFC Menu Log`; `REVELATE.LOG`

### `RES08` (resident, 896 B) → suggested `CFGLISTS`
- `rev96:REVELATION__rev96src/CFGLISTS.PAS:L31-57` **`cfglisttop`** (6 hits) — `CFGFILT`; `CFGUALT`
- `rev96:REVELATION__rev96src/CFGLISTS.PAS:L58-83` **`cfglistbot`** (6 hits) — `CFGLCLB`; `CFGFILB`

### `OVL00` (overlay, 15,236 B) → suggested `WFC`
- `rev96:REVELATION__rev96src/WFC.PAS:L749-792` **`SetupCurrentTitles`** (23 hits) — `Take Line Off Hook ALT-O`; `Local Logon        ALT-Y`
- `rev994:REVELATION__src994s5/WFC.PAS:L733-776` **`SetupCurrentTitles`** (23 hits) — `Take Line Off Hook ALT-O`; `Local Logon        ALT-Y`
- `rev96:REVELATION__rev96src/WFC.PAS:L313-376` **`getresultcode`** (6 hits) — `Hangup Requested [Initializing Modem`; `Modem not Responding...Code #2`
- `rev994:REVELATION__src994s5/WFC.PAS:L298-361` **`getresultcode`** (6 hits) — `Hangup Requested [Initializing Modem`; `Modem not Responding...Code #2`
- `rev96:REVELATION__rev96src/WFC.PAS:L845-1059` **`ReadTheMail`** (7 hits) — `Modem Port Blocked (Local IO Specifi`; `Which User Is Sending Mail:`
- `rev96:REVELATION__rev96src/WFC.PAS:L673-727` **`ExtendedKeyCheck`** (5 hits) — `Modem Port Blocked (Local IO Specifi`; `Waiting for a call or event`

### `OVL01` (overlay, 12,175 B) → suggested `LOGON1`
- `rev96:REVELATION__rev96src/LOGON1.PAS:L368-665` **`getuser`** (36 hits) — `TimeBank: No time left at logon, wit`; `ATTEMPT TO ACCESS SYSTEM WHEN LOCKED`
- `rev994:REVELATION__src994s5/LOGON1.PAS:L388-641` **`getuser`** (12 hits) — `TimeBank: No time left at logon, wit`; `ATTEMPT TO ACCESS SYSTEM WHEN LOCKED`
- `rev96:REVELATION__rev96src/LOGON1.PAS:L158-283` **`doshuttle`** (10 hits) — `Logged on to Shuttle Menu as`; `- was not validated.`
- `rev994:REVELATION__src994s5/LOGON1.PAS:L157-278` **`doshuttle`** (8 hits) — `Logged on to Shuttle Menu as`; `- was not validated.`
- `rev96:REVELATION__rev96src/LOGON1.PAS:L29-94` **`getpws`** (4 hits) — `ATTEMPT TO ACCESS SYSTEM WHEN LOCKED`; `Password - "`
- `rev994:REVELATION__src994s5/LOGON1.PAS:L29-92` **`getpws`** (3 hits) — `ATTEMPT TO ACCESS SYSTEM WHEN LOCKED`; `Password - "`

### `OVL02` (overlay, 3,070 B) → suggested `NEWUSERS`
- `rev96:REVELATION__rev96src/NEWUSERS.PAS:L82-123` **`p2`** (8 hits) — `NUYOUARE`; `NUSAVDON`
- `rev96:REVELATION__rev96src/NEWUSERS.PAS:L153-250` **`newuserinit`** (6 hits) — `Applying For Access`; `NEW USER`
- `rev96:REVELATION__rev96src/NEWUSERS.PAS:L38-56` **`showstuff`** (7 hits) — `disclaim.msg`; `disclaim`
- `rev96:REVELATION__rev96src/NEWUSERS.PAS:L124-152` **`newuser`** (5 hits) — `New User Letter`; `NUPLSWAI`
- `rev994:REVELATION__src994s5/NEWUSERS.PAS:L38-55` **`showstuff`** (5 hits) — `disclaim.msg`; `disclaim`
- `rev994:REVELATION__src994s5/NEWUSERS.PAS:L125-153` **`newuser`** (4 hits) — `New User Letter`; `NEWDONE`

### `OVL03` (overlay, 5,949 B) → suggested `LOGON2`
- `rev96:REVELATION__rev96src/LOGON2.PAS:L95-262` **`onlinetime`** (16 hits) — `logon.bat @F @L @B @G @T @R`; `LASTCALL.DAT`
- `rev994:REVELATION__src994s5/LOGON2.PAS:L95-295` **`onlinetime`** (7 hits) — `logon.bat @F @L @B @G @T @R`; `LASTCALL.DAT`
- `rev96:REVELATION__rev96src/LOGON2.PAS:L263-344` **`logoff`** (6 hits) — `logoff.bat @F @L @B @G @T @R`; `/ Time on:`
- `rev994:REVELATION__src994s5/LOGON2.PAS:L296-353` **`logoff`** (4 hits) — `logoff.bat @F @L @B @G @T @R`; `/ Time on:`
- `rev96:REVELATION__rev96src/LOGON2.PAS:L41-64` **`day_desc`** (3 hits) — `LOGHOL5`; `LOGHOL3`
- `rgy2k:RENEGADE__rgy2ksrc/boot.pas:L77-456` **`findbadpaths`** (2 hits) — `VOTING.DAT`; `NO CARRIER`

### `OVL04` (overlay, 8,243 B) → suggested `NEWVOTE`
- `rev96:REVELATION__rev96src/NEWVOTE.PAS:L336-441` **`showvotes`** (22 hits) — `Added a New User Voting Comment:`; `NVENTCOM`
- `rev96:REVELATION__rev96src/NEWVOTE.PAS:L460-524` **`vote1`** (10 hits) — `<< No User >>`; `NVTHANKS`
- `rev994:REVELATION__src994s5/NEWVOTE.PAS:L271-385` **`showvotes`** (3 hits) — `Added a New User Voting Comment:`; `infofrm1`
- `rev96:REVELATION__rev96src/NEWVOTE.PAS:L52-125` **`initnuvotes`** (5 hits) — `<< No User >>`; `nuv.dat`
- `rev96:REVELATION__rev96src/NEWVOTE.PAS:L525-574` **`addvote`** (3 hits) — `<< No User >>`; `USER.LST`
- `rev96:REVELATION__rev96src/NEWVOTE.PAS:L575-596` **`viewvotes`** (2 hits) — `<< No User >>`; `nuv.dat`

### `OVL05` (overlay, 8,928 B) → suggested `CASINO`
- `rev96:REVELATION__rev96src/CASINO.PAS:L427-489` **`hacking`** (12 hits) — `CANUMCOR`; `CAMAKEPW`
- `rev96:REVELATION__rev96src/CASINO.PAS:L355-426` **`darts`** (11 hits) — `CADRTRND`; `CADRTPMT`
- `rev96:REVELATION__rev96src/CASINO.PAS:L506-548` **`casinostuff`** (6 hits) — `Left The Casino With`; `Entered Casino With`
- `rev994:REVELATION__src994s5/CASINO.PAS:L541-598` **`casinostuff`** (3 hits) — `Left The Casino With`; `Entered Casino With`
- `rev96:REVELATION__rev96src/CASINO.PAS:L263-309` **`crapsgame`** (5 hits) — `CAYOUROL`; `CANOCASH`
- `rev96:REVELATION__rev96src/CASINO.PAS:L310-342` **`russian`** (5 hits) — `CARRPULL`; `CARRBANG`

### `OVL06` (overlay, 10,089 B) → suggested `TOPTEN`
- `rev96:REVELATION__rev96src/TOPTEN.PAS:L172-252` **`REVWAY`** (24 hits) — `TTBANN10`; `TTTOSAY2`
- `rev96:REVELATION__rev96src/TOPTEN.PAS:L352-410` **`ShowSomething`** (16 hits) — `TTVBAN12`; `TTSHOWM3`
- `rev96:REVELATION__rev96src/TOPTEN.PAS:L57-155` **`SortIt`** (3 hits) — `TTCALCST`; `TTHLFILE`
- `rev96:REVELATION__rev96src/TOPTEN.PAS:L156-171` **`ShowSomething`** (2 hits) — `TTSHOWME`; `TTTOSAY`
- `rev994:REVELATION__src994s5/TOPTEN.PAS:L174-277` **`REVWAY`** (2 hits) — `USER.LST`; `TOP10MNU`

### `OVL07` (overlay, 981 B) → suggested `WALL`
- `rev96:REVELATION__rev96src/WALL.PAS:L97-105` **`mainwall`** (3 hits) — `wall.msg`; `WALWYLAQ`
- `rev96:REVELATION__rev96src/WALL.PAS:L33-67` **`Readit`** (3 hits) — `WALBODY`; `WALTOP`

### `OVL08` (overlay, 2,699 B) → suggested `ANEWS`
- `rev96:REVELATION__rev96src/ANEWS.PAS:L108-222` **`AddNews`** (8 hits) — `ANGOAHEAD`; `ANSUBPMT`
- `rev96:REVELATION__rev96src/ANEWS.PAS:L58-107` **`ShowNews`** (3 hits) — `ANOUTLINE`; `ANNOTEXT`
- `rev96:REVELATION__rev96src/ANEWS.PAS:L223-230` **`astutenews`** (2 hits) — `anews.dat`; `anews.txt`
- `rev96:REVELATION__rev96src/ANEWS.PAS:L231-238` **`astuteedit`** (2 hits) — `anews.dat`; `anews.txt`
- `rev994:REVELATION__src994s5/ANEWS.PAS:L225-232` **`astutenews`** (2 hits) — `anews.dat`; `anews.txt`
- `rev994:REVELATION__src994s5/ANEWS.PAS:L233-241` **`astuteedit`** (2 hits) — `anews.dat`; `anews.txt`

### `OVL09` (overlay, 875 B) → suggested `ONELINER`
- `rev96:REVELATION__rev96src/ONELINER.PAS:L30-54` **`List`** (5 hits) — `ONELINER.DAT`; `ONEHEADR`
- `rev96:REVELATION__rev96src/ONELINER.PAS:L55-81` **`Add`** (2 hits) — `ONELINER.DAT`; `ONEGETIT`

### `OVL10` (overlay, 12,111 B) → suggested `QWK`
- `rev96:REVELATION__rev96src/QWK.PAS:L516-695` **`ScanMessages`** (31 hits) — `Generated .QWK Offline Mail Packet`; `CONTROLTYPE = RESET`
- `rev994:REVELATION__src994s5/QWK.PAS:L514-693` **`ScanMessages`** (21 hits) — `Generated .QWK Offline Mail Packet`; `CONTROLTYPE = RESET`
- `rev96:REVELATION__rev96src/QWK.PAS:L126-364` **`ExtractFrom128`** (19 hits) — `Uploaded .REP Offline Mail Packet`; `": Errors during de-compression`
- `rev994:REVELATION__src994s5/QWK.PAS:L126-363` **`ExtractFrom128`** (11 hits) — `Uploaded .REP Offline Mail Packet`; `": Errors during de-compression`
- `rev96:REVELATION__rev96src/ARCHIVE.PAS:L267-286` **`arcdecomp`** (3 hits) — `": Errors during de-compression`; `tgtest1.$$$`
- `rev994:REVELATION__src994s5/ARCHIVE.PAS:L286-302` **`arcdecomp`** (3 hits) — `": Errors during de-compression`; `tgtest1.$$$`

### `OVL11` (overlay, 2,370 B) → suggested `AUTOMSG`
- `rev96:REVELATION__rev96src/AUTOMSG.PAS:L65-132` **`wamsg`** (13 hits) — `Changed Auto-Message To:`; `AMISITOK`
- `rev96:REVELATION__rev96src/AUTOMSG.PAS:L27-64` **`readamsg`** (8 hits) — `(Posted Anonymously)`; `AMBORDERB`
- `rev994:REVELATION__src994s5/AUTOMSG.PAS:L27-78` **`readamsg`** (3 hits) — `(Posted Anonymously)`; `Anonymous`
- `rev994:REVELATION__src994s5/AUTOMSG.PAS:L79-156` **`wamsg`** (2 hits) — `Changed Auto-Message To:`; `auto.msg`
- `rgy2k:RENEGADE__rgy2ksrc/automsg.pas:L17-69` **`readamsg`** (2 hits) — `(Posted Anonymously)`; `Anonymous`

### `OVL12` (overlay, 923 B) → suggested `MENUS4`
- `rev96:REVELATION__rev96src/MENUS4.PAS:L25-59` **`autovalidationcmd`** (11 hits) — `-> Auto-Validation command executed `; `-> Already validated user executed A`
- `rev994:REVELATION__src994s5/MENUS4.PAS:L25-66` **`autovalidationcmd`** (6 hits) — `-> Auto-Validation command executed `; `-> Already validated user executed A`

### `OVL14` (overlay, 3,918 B) → suggested `MISC2`
- `rev96:REVELATION__rev96src/MISC2.PAS:L87-151` **`abbs`** (13 hits) — `Added to BBS list:`; `bbslist.msg`
- `rev96:REVELATION__rev96src/MISC2.PAS:L54-86` **`bulletins`** (4 hits) — `bulletin;bullet`; `bulletin;`
- `rev994:REVELATION__src994s5/MISC2.PAS:L91-162` **`abbs`** (2 hits) — `Added to BBS list:`; `bbslist.msg`
- `rev994:REVELATION__src994s5/MISC2.PAS:L163-241` **`abbs`** (2 hits) — `Added to BBS list:`; `bbslist.msg`
- `rev994:REVELATION__src994s5/MISC2.PAS:L58-90` **`bulletins`** (2 hits) — `bulletin;bullet`; `bulletin;`
- `rgy2k:RENEGADE__rgy2ksrc/bulletin.pas:L24-56` **`bulletins`** (2 hits) — `bulletin;bullet`; `bulletin;`

### `OVL15` (overlay, 5,694 B) → suggested `FILE13`
- `rev96:REVELATION__rev96src/FILE13.PAS:L308-374` **`sort`** (5 hits) — `FBSRTPMT`; `FBRESCAQ`
- `rev96:REVELATION__rev96src/FILE13.PAS:L220-253` **`sortfiles`** (5 hits) — `FBSRTBP`; `FBSRTC`
- `rev96:REVELATION__rev96src/FILE13.PAS:L254-307` **`scanfiles`** (3 hits) — `FBSRTMKA`; `FBSRTMKF`

### `OVL16` (overlay, 9,345 B) → suggested `FILE12`
- `rev96:REVELATION__rev96src/FILE12.PAS:L142-532` **`processhangup`** (54 hits) — `Not In Upload Batch Queue - Hungup A`; `Hanging up and taking phone off hook`
- `rev994:REVELATION__src994s5/FILE12.PAS:L139-502` **`plural`** (14 hits) — `Not In Upload Batch Queue - Hungup A`; `Hanging up and taking phone off hook`
- `rev994:REVELATION__src994s5/FILE6.PAS:L342-808` **`plural`** (8 hits) — `Not In Upload Batch Queue - Hungup A`; `Hanging up and taking phone off hook`
- `rgy2k:RENEGADE__rgy2ksrc/file12.pas:L132-535` **`UpFile`** (4 hits) — `Hanging up and taking phone off hook`; `Hanging up phone again...`
- `rev96:REVELATION__rev96src/FILE1.PAS:L680-977` **`ul`** (5 hits) — `file saved for later resume`; `FBULNOTR`
- `rev96:REVELATION__rev96src/FILE6.PAS:L355-528` **`sprtcl`** (7 hits) — `NDAVL4PG`; `FBBPROTP`

### `OVL17` (overlay, 2,801 B) → suggested `FILE10`
- `rev96:REVELATION__rev96src/FILE10.PAS:L60-160` **`valfiles`** (11 hits) — `^5^1Validate ^9[^2Y^9/^2N^9, ^2V^9/^`; `FBVALTOP`
- `rev96:REVELATION__rev96src/FILE10.PAS:L25-59` **`creditfile`** (5 hits) — `FPFILEND`; `FBFILPTZ`
- `rev96:REVELATION__rev96src/FILE10.PAS:L161-187` **`validatefiles`** (3 hits) — `FBVALPMT`; `FBAFSRC`

### `OVL18` (overlay, 10,662 B) → suggested `FILE5`
- `rev96:REVELATION__rev96src/FILE5.PAS:L84-449` **`restr1`** (42 hits) — `tgtemp1.bat`; `FILENAME.`
- `rev994:REVELATION__src994s5/FILE5.PAS:L84-481` **`restr1`** (9 hits) — `tgtemp1.bat`; `FILENAME.`
- `rev96:REVELATION__rev96src/FILE5.PAS:L454-545` **`uploadfiles`** (4 hits) — `FBULALLA`; `FBUALLM`
- `rgy2k:RENEGADE__rgy2ksrc/file5.pas:L59-451` **`docmd`** (3 hits) — `FILENAME.`; `CONVERT`
- `rev96:REVELATION__rev96src/ARCHIVE.PAS:L578-1105` **`cvtfiles`** (2 hits) — `tgtemp1.bat`; `FILENAME.`
- `rev994:REVELATION__src994s5/ARCHIVE.PAS:L586-1101` **`cvtfiles`** (2 hits) — `tgtemp1.bat`; `FILENAME.`

### `OVL19` (overlay, 4,240 B) → suggested `SYSOP11`
- `rev96:REVELATION__rev96src/SYSOP11.PAS:L136-197` **`sfl`** (14 hits) — `4. ACS required  :"`; `2. Help files    :`
- `rev994:REVELATION__src994s5/SYSOP11.PAS:L136-197` **`sfl`** (14 hits) — `4. ACS required  :"`; `2. Help files    :`
- `rgy2k:RENEGADE__rgy2ksrc/sysop7.pas:L203-518` **`sfl`** (10 hits) — `5. Password      :`; `6. Fallback menu :`
- `rev96:REVELATION__rev96src/SYSOP11.PAS:L108-131` **`showlogs`** (6 hits) — `Date (MM/DD/YY) or # days ago (0-`; `SysOp Logs available for up to`
- `rev994:REVELATION__src994s5/SYSOP11.PAS:L108-131` **`showlogs`** (6 hits) — `Date (MM/DD/YY) or # days ago (0-`; `SysOp Logs available for up to`
- `rgy2k:RENEGADE__rgy2ksrc/sysop11.pas:L96-123` **`showlogs`** (3 hits) — `SysOp Logs available for up to`; `SysOp Log not found.`

### `OVL20` (overlay, 2,163 B) → suggested `SYSOP10`
- `rev96:REVELATION__rev96src/SYSOP10.PAS:L25-88` **`initvotes`** (7 hits) — `Enter A Blank Line For The Last Choi`; `^5^1Voting Editor ^9[^21^9-^220^9, ^`
- `rev994:REVELATION__src994s5/SYSOP10.PAS:L25-88` **`initvotes`** (7 hits) — `Enter A Blank Line For The Last Choi`; `^5^1Voting Editor ^9[^21^9-^220^9, ^`
- `rev96:REVELATION__rev96src/SYSOP10.PAS:L89-131` **`VotePrint`** (5 hits) — `Beginning output to file "VOTES.TXT"`; `Output complete.`
- `rev994:REVELATION__src994s5/SYSOP10.PAS:L89-131` **`VotePrint`** (5 hits) — `Beginning output to file "VOTES.TXT"`; `Output complete.`
- `rev96:REVELATION__rev96src/SYSOP10.PAS:L132-196` **`initvotes`** (3 hits) — `<< No Question >>`; `No Comment`
- `rev994:REVELATION__src994s5/INITREV.PAS:L1083-1100` **`make_voting_dat`** (3 hits) — `<< No Question >>`; `No Comment`

### `OVL21` (overlay, 14,832 B) → suggested `SYSOP9`
- `rev96:REVELATION__rev96src/SYSOP9.PAS:L150-460` **`dlbem`** (63 hits) — `^5^1How Many File Points To Validate`; `^9[^2D^9]^1 Dir. Header         ^9[^`
- `rev994:REVELATION__src994s5/SYSOP9.PAS:L150-460` **`dlbem`** (63 hits) — `^5^1How Many File Points To Validate`; `^9[^2D^9]^1 Dir. Header         ^9[^`
- `rev96:REVELATION__rev96src/SYSOP9.PAS:L481-611` **`atyp`** (11 hits) — `^5^1File Base Editor ^9[^2?^9/^2Help`; `^5^1Delete How Many Boards ^9[^21^9-`
- `rev994:REVELATION__src994s5/SYSOP9.PAS:L481-611` **`atyp`** (11 hits) — `^5^1File Base Editor ^9[^2?^9/^2Help`; `^5^1Delete How Many Boards ^9[^21^9-`
- `rev96:REVELATION__rev96src/SYSOP8.PAS:L198-549` **`bem`** (11 hits) — `^9[^2F^9]^1 First Entry In List ^9[^`; `^9[^2J^9]^1 Jump To Entry       ^9[^`
- `rev994:REVELATION__src994s5/SYSOP8.PAS:L198-549` **`bem`** (11 hits) — `^9[^2F^9]^1 First Entry In List ^9[^`; `^9[^2J^9]^1 Jump To Entry       ^9[^`

### `OVL22` (overlay, 17,748 B) → suggested `SYSOP8`
- `rev96:REVELATION__rev96src/SYSOP8.PAS:L198-549` **`bem`** (74 hits) — `^9[^2C^9]^1 Center Code Strip   ^9[^`; `^9[^2O^9]^1 Origin Line Strip   ^9[^`
- `rev994:REVELATION__src994s5/SYSOP8.PAS:L198-549` **`bem`** (74 hits) — `^9[^2C^9]^1 Center Code Strip   ^9[^`; `^9[^2O^9]^1 Origin Line Strip   ^9[^`
- `rev96:REVELATION__rev96src/SYSOP8.PAS:L565-711` **`anont`** (18 hits) — `^5^1Board Number To Delete ^9[^21^9-`; `^5^1Delete How Many Boards ^9[^21^9-`
- `rev994:REVELATION__src994s5/SYSOP8.PAS:L565-711` **`anont`** (18 hits) — `^5^1Board Number To Delete ^9[^21^9-`; `^5^1Delete How Many Boards ^9[^21^9-`
- `rev96:REVELATION__rev96src/SYSOP9.PAS:L150-460` **`dlbem`** (12 hits) — `^9[^2F^9]^1 First Entry In List ^9[^`; `^9[^2[^9]^1 Back One Entry      ^9[^`
- `rev994:REVELATION__src994s5/SYSOP9.PAS:L150-460` **`dlbem`** (12 hits) — `^9[^2F^9]^1 First Entry In List ^9[^`; `^9[^2[^9]^1 Back One Entry      ^9[^`

### `OVL23` (overlay, 15,615 B) → suggested `SYSOP7`
- `rev96:REVELATION__rev96src/SYSOP7.PAS:L298-635` **`sfl`** (69 hits) — `^5^1New Forced Menu Help-Level ^9[^2`; `^9[^2E^9]^1 Edit Commands       ^9[^`
- `rev994:REVELATION__src994s5/SYSOP7.PAS:L298-635` **`sfl`** (69 hits) — `^5^1New Forced Menu Help-Level ^9[^2`; `^9[^2E^9]^1 Edit Commands       ^9[^`
- `rev96:REVELATION__rev96src/SYSOP7.PAS:L198-253` **`insertmenufile`** (7 hits) — `^5^1Enter Filename To Insert ^9[^21^`; `File Appears To Exist - Overwrite`
- `rev994:REVELATION__src994s5/SYSOP7.PAS:L198-253` **`insertmenufile`** (7 hits) — `^5^1Enter Filename To Insert ^9[^21^`; `File Appears To Exist - Overwrite`
- `rev96:REVELATION__rev96src/SYSOP7.PAS:L172-197` **`deletemenufile`** (6 hits) — `^5^1Enter Filename To Delete ^9[^21^`; `^7Error Deleting File.`
- `rev994:REVELATION__src994s5/SYSOP7.PAS:L172-197` **`deletemenufile`** (6 hits) — `^5^1Enter Filename To Delete ^9[^21^`; `^7Error Deleting File.`

### `OVL24` (overlay, 2,380 B) → suggested `SYSOP7M`
- `rev96:REVELATION__rev96src/SYSOP7M.PAS:L27-146` **`memm`** (21 hits) — `^5^1Command Edit ^9[^2?^9/^2Help^9]:`; `^5^1Begin Editing At Which ^9[^21^9-`
- `rev994:REVELATION__src994s5/SYSOP7M.PAS:L27-140` **`memm`** (19 hits) — `^5^1Command Edit ^9[^2?^9/^2Help^9]:`; `^5^1Begin Editing At Which ^9[^21^9-`
- `rev96:REVELATION__rev96src/SYSOP8.PAS:L198-549` **`bem`** (2 hits) — `^5^1Begin Editing At Which ^9[^21^9-`; `^9[^2Q^9]^1 Quit`
- `rev994:REVELATION__src994s5/SYSOP8.PAS:L198-549` **`bem`** (2 hits) — `^5^1Begin Editing At Which ^9[^21^9-`; `^9[^2Q^9]^1 Quit`
- `rgy2k:RENEGADE__rgy2ksrc/sysop7m.pas:L17-112` **`memm`** (2 hits) — `Jump to entry:`; `Command #`

### `OVL25` (overlay, 8,324 B) → suggested `SYSOP6`
- `rev96:REVELATION__rev96src/SYSOP6.PAS:L127-276` **`eem`** (33 hits) — `^5^1New Schedule Type ^9[^2A^9,^2C^9`; `^5^1Active ^9[^2W^9/^2Weekly^9, ^2M^`
- `rev994:REVELATION__src994s5/SYSOP6.PAS:L114-246` **`eem`** (31 hits) — `^5^1New Schedule Type ^9[^2A^9,^2C^9`; `^5^1Active ^9[^2W^9/^2Weekly^9, ^2M^`
- `rev96:REVELATION__rev96src/SYSOP6.PAS:L277-355` **`eep`** (11 hits) — `^5^9[^2D^9]^1 Delete Event        ^9`; `^9[^2E^9]^1 Edit An Event       ^9[^`
- `rev994:REVELATION__src994s5/SYSOP6.PAS:L247-325` **`eep`** (11 hits) — `^5^9[^2D^9]^1 Delete Event        ^9`; `^9[^2E^9]^1 Edit An Event       ^9[^`
- `rev96:REVELATION__rev96src/SYSOP9.PAS:L150-460` **`dlbem`** (2 hits) — `^5^1Edit Menu ^9[^2?^9/^2Help^9]: ^1`; `^5^1Jump To Entry:`
- `rev994:REVELATION__src994s5/SYSOP9.PAS:L150-460` **`dlbem`** (2 hits) — `^5^1Edit Menu ^9[^2?^9/^2Help^9]: ^1`; `^5^1Jump To Entry:`

### `OVL26` (overlay, 7,041 B) → suggested `SYSOP4`
- `rev96:REVELATION__rev96src/SYSOP4.PAS:L205-461` **`pl`** (21 hits) — `Enter "." on a seperate line to exit`; `[ ^S : Sign date  ^B : Spinning curs`
- `rev994:REVELATION__src994s5/SYSOP4.PAS:L205-461` **`pl`** (21 hits) — `Enter "." on a seperate line to exit`; `[ ^S : Sign date  ^B : Spinning curs`
- `rgy2k:RENEGADE__rgy2ksrc/sysop4.pas:L164-417` **`pl`** (17 hits) — `Not all of file read.`; `Illegal filename.`
- `rgy2k:RENEGADE__rgy2ksrc/archive1.pas:L357-537` **`okname`** (2 hits) — `Illegal filename.`; `Filename:`
- `rgy2k:RENEGADE__rgy2ksrc/mail1.pas:L1279-1583` **`uploadfile`** (2 hits) — `Replace line`; `Delete line`

### `OVL27` (overlay, 884 B) → suggested `SYSOP2`
- `rev96:REVELATION__rev96src/SYSOP2.PAS:L34-73` **`changestuff`** (10 hits) — `G. New user and Auto-Validation sett`; `Enter selection (A-G,K,N,S,Z) [Q]uit`
- `rev994:REVELATION__src994s5/SYSOP2.PAS:L34-75` **`changestuff`** (10 hits) — `G. New user and Auto-Validation sett`; `Enter selection (A-G,K,N,S,Z) [Q]uit`

### `OVL28` (overlay, 1,120 B) → suggested `SYSOP2Z`
- `rev96:REVELATION__rev96src/SYSOP2Z.PAS:L25-81` **`pocolors`** (4 hits) — `Enter selection [!,A,B]:`; `A. Edit Multiple colors`
- `rev994:REVELATION__src994s5/SYSOP2Z.PAS:L25-81` **`pocolors`** (4 hits) — `Enter selection [!,A,B]:`; `A. Edit Multiple colors`

### `OVL29` (overlay, 1,738 B) → suggested `SYSOP2I`
- `rev96:REVELATION__rev96src/SYSOP2I.PAS:L33-108` **`pofido`** (16 hits) — `Enter selection (A-D,!,1-3) [Q]uit:`; `!. Hold Non-SysOp NetMail :`
- `rev994:REVELATION__src994s5/SYSOP2I.PAS:L33-108` **`pofido`** (16 hits) — `Enter selection (A-D,!,1-3) [Q]uit:`; `!. Hold Non-SysOp NetMail :`
- `rgy2k:RENEGADE__rgy2ksrc/rg_mcfg.pas:L348-677` **`bem`** (3 hits) — `Enter new origin line`; `EchoMail`
- `rgy2k:RENEGADE__rgy2ksrc/sysop8.pas:L188-505` **`bem`** (2 hits) — `Enter new origin line`; `EchoMail`

### `OVL30` (overlay, 4,778 B) → suggested `SYSOP2G`
- `rev96:REVELATION__rev96src/SYSOP2G.PAS:L115-217` **`ponewauto`** (20 hits) — `^1Enter Selection ^9[^2A^9-^2I^9, ^2`; `Toggle AR Flag? (A-Z) <CR>=Quit [`
- `rev994:REVELATION__src994s5/SYSOP2G.PAS:L115-216` **`ponewauto`** (20 hits) — `^1Enter Selection ^9[^2A^9-^2I^9, ^2`; `Toggle AR Flag? (A-Z) <CR>=Quit [`
- `rgy2k:RENEGADE__rgy2ksrc/sysop3.pas:L475-646` **`get_f_ac`** (2 hits) — `] [?]Help [Q]uit :`; `Restrictions [`
- `rgy2k:RENEGADE__rgy2ksrc/sysop3.pas:L733-757` **`chhflags`** (2 hits) — `] [?]Help [Q]uit :`; `Restrictions [`

### `OVL31` (overlay, 2,416 B) → suggested `SYSOP2F`
- `rev96:REVELATION__rev96src/SYSOP2F.PAS:L33-113` **`pofilesconfig`** (23 hits) — `F. "To-SysOp" file base           :`; `D. Base file size per 1 file point:`
- `rev994:REVELATION__src994s5/SYSOP2F.PAS:L33-111` **`pofilesconfig`** (14 hits) — `B. Upload/download ratio          :`; `C. Auto file point compensation   :`
- `rgy2k:RENEGADE__rgy2ksrc/sysop2f.pas:L15-88` **`pofilesconfig`** (5 hits) — `New min resume k-bytes:`; `)  (255 to disable)`
- `rev96:REVELATION__rev96src/SYSOP2B.PAS:L76-283` **`pofile`** (3 hits) — `In-active`; `Active`
- `rev994:REVELATION__src994s5/SYSOP2B.PAS:L76-275` **`pofile`** (3 hits) — `In-active`; `Active`

### `OVL32` (overlay, 4,558 B) → suggested `SYSOP2FA`
- `rev96:REVELATION__rev96src/SYSOP2FA.PAS:L34-212` **`poarcconfig`** (37 hits) — `3. Interior list method   :`; `1. Active                 :`
- `rev994:REVELATION__src994s5/SYSOP2FA.PAS:L43-205` **`poarcconfig`** (31 hits) — `3. Interior list method   :`; `1. Active                 :`
- `rgy2k:RENEGADE__rgy2ksrc/sysop2l.pas:L35-195` **`poarcconfig`** (15 hits) — `Edit menu: (1-8,[,],Q) :`; `Insert before which (1-`
- `rgy2k:RENEGADE__rgy2ksrc/sysop5.pas:L228-519` **`gfepi`** (3 hits) — `Insert before which (1-`; `<CR>Redisplay screen`
- `rgy2k:RENEGADE__rgy2ksrc/sysop9.pas:L152-375` **`dlbem`** (2 hits) — `<CR>Redisplay screen`; `Quit and save`

### `OVL35` (overlay, 2,146 B) → suggested `SYSOP2C`
- `rev96:REVELATION__rev96src/SYSOP2C.PAS:L32-92` **`poslsettings`** (20 hits) — `Enter selection (A-S) [Q]uit :`; `S. ULs auto-credited  :`
- `rev994:REVELATION__src994s5/SYSOP2C.PAS:L32-89` **`poslsettings`** (19 hits) — `Enter selection (A-S) [Q]uit :`; `S. ULs auto-credited  :`

### `OVL36` (overlay, 6,665 B) → suggested `SYSOP2B`
- `rev96:REVELATION__rev96src/SYSOP2B.PAS:L76-283` **`pofile`** (57 hits) — `New BBS phone number, entered in the`; `Enter selection (A-K,!,1-7) [Q]uit :`
- `rev994:REVELATION__src994s5/SYSOP2B.PAS:L76-275` **`pofile`** (56 hits) — `New BBS phone number, entered in the`; `System 3 Security Requirement:`
- `rgy2k:RENEGADE__rgy2ksrc/sysop2a.pas:L60-203` **`pofile`** (10 hits) — `New pre-event warning time [`; `New new-user password:`
- `rev96:REVELATION__rev96src/SYSOP2B.PAS:L47-75` **`gettimerange`** (7 hits) — `All entries in 24 hour time.  Hour: `; `Starting time:`
- `rev994:REVELATION__src994s5/SYSOP2B.PAS:L47-75` **`gettimerange`** (7 hits) — `All entries in 24 hour time.  Hour: `; `Starting time:`
- `rgy2k:RENEGADE__rgy2ksrc/sysop2a.pas:L34-59` **`gettimerange`** (7 hits) — `All entries in 24 hour time.  Hour: `; `Starting time:`

### `OVL37` (overlay, 761 B) → suggested `SYSOP3`
- `rev96:REVELATION__rev96src/SYSOP3.PAS:L31-51` **`restric_list`** (8 hits) — `Back/downspacing restricted`; `VPosts marked unvalidated`
- `rev994:REVELATION__src994s5/SYSOP3.PAS:L31-51` **`restric_list`** (8 hits) — `Back/downspacing restricted`; `VPosts marked unvalidated`
- `rgy2k:RENEGADE__rgy2ksrc/sysop3.pas:L22-40` **`restric_list`** (5 hits) — `VPosts marked unvalidated`; `2No post/call ratio check`

### `OVL38` (overlay, 6,636 B) → suggested `SYSOP2A`
- `rev96:REVELATION__rev96src/SYSOP2A.PAS:L133-325` **`GetResultCode`** (29 hits) — `No call modem re-initialization:`; `(X)ON/XOFF, (H)ard-wired carrier`
- `rev994:REVELATION__src994s5/SYSOP2A.PAS:L132-323` **`GetResultCode`** (29 hits) — `No call modem re-initialization:`; `(X)ON/XOFF, (H)ard-wired carrier`
- `rev994:REVELATION__src994s5/INITREV.PAS:L785-824` **`make_modem_dat`** (10 hits) — `CONNECT 14400`; `CONNECT 19200`
- `rgy2k:RENEGADE__rgy2ksrc/sysop2b.pas:L57-260` **`WhichBaud`** (9 hits) — `CONNECT 14400`; `CONNECT 19200`
- `rev96:REVELATION__rev96src/SYSOP2A.PAS:L54-81` **`newmodemstring`** (6 hits) — `"~" for a half-second delay`; `"|" for a carriage return`
- `rev994:REVELATION__src994s5/SYSOP2A.PAS:L54-81` **`newmodemstring`** (6 hits) — `"~" for a half-second delay`; `"|" for a carriage return`

### `OVL39` (overlay, 10,702 B) → suggested `SYSOP1`
- `rev96:REVELATION__rev96src/SYSOP1.PAS:L162-412` **`pprint`** (53 hits) — `^5^1Select ^9[^21^9-^23^9, ^2Q^9/^2Q`; `^1<D>L Log    :^2 N/A for BiDirectio`
- `rev994:REVELATION__src994s5/SYSOP1.PAS:L155-400` **`pprint`** (45 hits) — `^9[^2P^9] ^1Log position: ^1Filename`; `^5^1Begin Editing At Which ^9[^20^9-`
- `rev96:REVELATION__rev96src/SYSOP1.PAS:L430-495` **`nar`** (10 hits) — `^5^9[^2D^9]^1 Delete Protocol     ^9`; `^9[^2E^9]^1 Edit A Protocol     ^9[^`
- `rev994:REVELATION__src994s5/SYSOP1.PAS:L418-483` **`nar`** (10 hits) — `^5^9[^2D^9]^1 Delete Protocol     ^9`; `^9[^2E^9]^1 Edit A Protocol     ^9[^`
- `rev96:REVELATION__rev96src/SYSOP1.PAS:L30-43` **`ee_help`** (4 hits) — `^9[^2J^9]^1 Jump To Entry       ^9[^`; `^5^9[^2#^9]^1 Modify Item         ^9`
- `rev994:REVELATION__src994s5/SYSOP1.PAS:L30-43` **`ee_help`** (4 hits) — `^9[^2J^9]^1 Jump To Entry       ^9[^`; `^5^9[^2#^9]^1 Modify Item         ^9`

### `OVL40` (overlay, 9,652 B) → suggested `MENUS2`
- `rev96:REVELATION__rev96src/MENUS2.PAS:L173-221` **`sfl`** (8 hits) — `MNUCLH2D`; `MNUCLH2B`
- `rev96:REVELATION__rev96src/MENUS2.PAS:L31-160` **`readin`** (4 hits) — `MNUFBMSG`; `MNUISMSG`
- `rev96:REVELATION__rev96src/MENUS2.PAS:L361-403` **`dotitles`** (2 hits) — `MNUDTE0`; `MNUDTNB`
- `rev994:REVELATION__src994s5/MENUS2.PAS:L31-163` **`readin`** (2 hits) — `FIRSTCMD`; `GTITLE`
- `rgy2k:RENEGADE__rgy2ksrc/menus2.pas:L19-163` **`readin`** (2 hits) — `FIRSTCMD`; `GTITLE`

### `OVL41` (overlay, 9,578 B) → suggested `REVINIT`
- `rev96:REVELATION__rev96src/REVINIT.PAS:L142-489` **`findbadpaths`** (37 hits) — `System User Count does not match USE`; `.SYS - Running Revelation In Normal `
- `rev994:REVELATION__src994s5/REVINIT.PAS:L139-461` **`findbadpaths`** (33 hits) — `System User Count does not match USE`; `Bad or missing NETWORK.DAT - creatin`
- `rev96:REVELATION__rev96src/REVINIT.PAS:L490-553` **`init`** (9 hits) — `Please set the date & time, it is re`; `MultiNode supports up to 9 nodes, wi`
- `rev994:REVELATION__src994s5/REVINIT.PAS:L462-525` **`init`** (7 hits) — `Please set the date & time, it is re`; `MultiNode supports up to 9 nodes, wi`
- `rgy2k:RENEGADE__rgy2ksrc/boot.pas:L77-456` **`findbadpaths`** (8 hits) — `Bad or missing EVENTS.DAT - creating`; `This path is bad or missing.`
- `rev994:REVELATION__src994s5/INITREV.PAS:L1186-1347` **`dostuff`** (5 hits) — `shortmsg.dat`; `uploads.dat`

### `OVL42` (overlay, 14,330 B) → suggested `COMMON1`
- `rev96:REVELATION__rev96src/COMMON1.PAS:L442-736` **`CheckBounds`** (11 hits) — `REDRAW : Redraw Screen`; `PAGE   : Activate Page`
- `rev994:REVELATION__src994s5/COMMON1.PAS:L448-742` **`CheckBounds`** (11 hits) — `REDRAW : Redraw Screen`; `PAGE   : Activate Page`
- `rev96:REVELATION__rev96src/COMMON1.PAS:L737-843` **`chat`** (14 hits) — `>> Carrier lost ...`; `-{ Recorded in CHAT`
- `rev96:REVELATION__rev96src/COMMON1.PAS:L916-956` **`exiterrorlevel`** (5 hits) — `Generate a run-time error? [Yes] :`; `Enter ERRORLEVEL (-1 to abort) :`
- `rev994:REVELATION__src994s5/COMMON1.PAS:L938-978` **`exiterrorlevel`** (5 hits) — `Generate a run-time error? [Yes] :`; `Enter ERRORLEVEL (-1 to abort) :`
- `rev994:REVELATION__src994s5/COMMON1.PAS:L743-859` **`chat`** (7 hits) — `>> Carrier lost ...`; `-{ Recorded in CHAT`

### `OVL43` (overlay, 14,069 B) → suggested `COMMON2`
- `rev96:REVELATION__rev96src/COMMON2.PAS:L67-381` **`skey1`** (15 hits) — `Auto chat buffering - [O]ff [S]epera`; `Activity trapping - [O]ff [S]eperate`
- `rev994:REVELATION__src994s5/COMMON2.PAS:L67-355` **`skey1`** (15 hits) — `Auto chat buffering - [O]ff [S]epera`; `Activity trapping - [O]ff [S]eperate`
- `rev96:REVELATION__rev96src/COMMON2.PAS:L809-882` **`tleft`** (11 hits) — `++ Logged user off in preparation fo`; `TimeBank: Time expired, withdrew`
- `rgy2k:RENEGADE__rgy2ksrc/common2.pas:L529-828` **`skey1`** (6 hits) — `Log options - [T]rap activity [C]hat`; `Temporary SysOp access granted.`
- `rev994:REVELATION__src994s5/COMMON2.PAS:L783-860` **`tleft`** (4 hits) — `++ Logged user off in preparation fo`; `TimeBank: Time expired, withdrew`
- `rev96:REVELATION__rev96src/COMMON2.PAS:L939-959` **`readinmacros`** (2 hits) — `!!! "MACRO.LST" file not found.  Cre`; `macro.lst`

### `OVL44` (overlay, 22,425 B) → suggested `UEDIT`
- `rev96:REVELATION__rev96src/UEDIT.PAS:L1197-1231` **`CheckDelete`** (9 hits) — `* Attempt to delete user:`; `User Deletion`
- `rev96:REVELATION__rev96src/UEDIT.PAS:L524-877` **`ModifyConfig`** (9 hits) — `LCVBA*PEKM1234`; `UEDCLOSD`
- `rev96:REVELATION__rev96src/UEDIT.PAS:L886-1196` **`WinPrompt`** (5 hits) — `Message Stats/Posts`; `Total / Today`
- `rev994:REVELATION__src994s5/UEDIT.PAS:L887-1197` **`WinPrompt`** (4 hits) — `Message Stats/Posts`; `Total / Today`
- `rev96:REVELATION__rev96src/UEDIT.PAS:L1301-1438` **`Redraw`** (6 hits) — `Validated`; `INFOFRM1`
- `rev994:REVELATION__src994s5/UEDIT.PAS:L1198-1236` **`CheckDelete`** (2 hits) — `* Attempt to delete user:`; `User Deletion`

### `OVL45` (overlay, 7,705 B) → suggested `MISC4`
- `rev96:REVELATION__rev96src/MISC4.PAS:L147-320` **`dumptofile`** (6 hits) — `** Aborted InfoForm.  Answers not sa`; `** InfoForm not found: "`
- `rev994:REVELATION__src994s5/MISC4.PAS:L147-320` **`dumptofile`** (6 hits) — `** Aborted InfoForm.  Answers not sa`; `** InfoForm not found: "`
- `rev96:REVELATION__rev96src/MISC4.PAS:L345-410` **`usernmatch`** (9 hits) — `MSCIFUTO`; `MSCNOEMA`
- `rev96:REVELATION__rev96src/MISC4.PAS:L411-444` **`readasw1`** (8 hits) — `MSCEIFFN`; `MSCAFTLQ`
- `rev96:REVELATION__rev96src/MISC4.PAS:L41-123` **`DumpInfoForm`** (4 hits) — `** InfoForm not found: "`; `** Answered InfoForm "`
- `rev994:REVELATION__src994s5/MISC4.PAS:L41-123` **`DumpInfoForm`** (3 hits) — `** InfoForm not found: "`; `** Answered InfoForm "`

### `OVL46` (overlay, 12,387 B) → suggested `CUSER`
- `rev96:REVELATION__rev96src/CUSER.PAS:L250-302` **`dopw`** (12 hits) — `Changed password.`; `CUSUSURQ`
- `rev96:REVELATION__rev96src/CUSER.PAS:L166-228` **`doname`** (6 hits) — `That name is already in use.`; `Unacceptable Name :`
- `rev96:REVELATION__rev96src/CUSER.PAS:L551-599` **`liststf`** (8 hits) — `Foreground:`; `Background:`
- `rev994:REVELATION__src994s5/CUSER.PAS:L178-242` **`doname`** (3 hits) — `That name is already in use.`; `Unacceptable Name :`
- `rev994:REVELATION__src994s5/CUSER.PAS:L590-638` **`liststf`** (6 hits) — `QL0123456789`; `Foreground:`
- `rev96:REVELATION__rev96src/CUSER.PAS:L533-550` **`stf`** (7 hits) — `Y/N question`; `Input line`

### `OVL47` (overlay, 2,881 B) → suggested `MISC3`
- `rev96:REVELATION__rev96src/MISC3.PAS:L62-136` **`mmacroo`** (10 hits) — `!!! "MACRO.LST" file not found.  Cre`; `macro.lst`
- `rev96:REVELATION__rev96src/MISC3.PAS:L46-61` **`listmacs`** (6 hits) — `MSCLMACE`; `MSCLMACF`
- `rev994:REVELATION__src994s5/MISC3.PAS:L63-149` **`mmacroo`** (3 hits) — `!!! "MACRO.LST" file not found.  Cre`; `macro.lst`
- `rev96:REVELATION__rev96src/COMMON2.PAS:L939-959` **`readinmacros`** (2 hits) — `!!! "MACRO.LST" file not found.  Cre`; `macro.lst`
- `rev994:REVELATION__src994s5/COMMON2.PAS:L1128-1148` **`readinmacros`** (2 hits) — `!!! "MACRO.LST" file not found.  Cre`; `macro.lst`
- `rev96:REVELATION__rev96src/MISC3.PAS:L137-188` **`finduserws`** (4 hits) — `MSCFUANF`; `MSCFUNA`

### `OVL48` (overlay, 10,861 B) → suggested `MISC1`
- `rev96:REVELATION__rev96src/MISC1.PAS:L356-444` **`cantdeposit`** (26 hits) — `TimeBank: Deposited`; `TimeBank: Withdrew`
- `rev96:REVELATION__rev96src/MISC1.PAS:L254-349` **`reqchat`** (10 hits) — `[F10] to Chat  [C+F10] for Vertical `; `Tried chatting more than`
- `rev96:REVELATION__rev96src/MISC1.PAS:L536-615` **`vote1`** (9 hits) — `voting.dat`; `MSCSNOVT`
- `rev96:REVELATION__rev96src/MISC1.PAS:L465-523` **`showvotes`** (9 hits) — `MSCINAVQ`; `MSCVSELC`
- `rev994:REVELATION__src994s5/MISC1.PAS:L382-475` **`cantdeposit`** (3 hits) — `TimeBank: Deposited`; `TimeBank: Withdrew`
- `rev994:REVELATION__src994s5/MISC1.PAS:L292-375` **`reqchat`** (3 hits) — `Tried chatting more than`; `nosysop`

### `OVL49` (overlay, 5,428 B) → suggested `MSG0`
- `rev96:REVELATION__rev96src/MSG0.PAS:L234-314` **`InputMessage`** (10 hits) — `* Origin:`; `MBAFTEDT`
- `rev96:REVELATION__rev96src/MSG0.PAS:L159-195` **`DoFirst`** (6 hits) — `MBUPREWM`; `MBSUBJAB`
- `rev994:REVELATION__src994s5/MSG0.PAS:L236-319` **`InputMessage`** (4 hits) — `* Origin:`; `MSGTMP$$`
- `rev96:REVELATION__rev96src/MSG0.PAS:L141-158` **`MsgUpload`** (2 hits) — `MBULLFNP`; `MSGTMP`
- `rev96:REVELATION__rev96src/QWK.PAS:L126-364` **`ExtractFrom128`** (2 hits) — `* Origin:`; `MSGTMP`
- `rev994:REVELATION__src994s5/QWK.PAS:L126-363` **`ExtractFrom128`** (2 hits) — `* Origin:`; `MSGTMP`

### `OVL50` (overlay, 11,275 B) → suggested `FSE`
- `rev96:REVELATION__rev96src/FSE.PAS:L1073-1160` **`processkey`** (3 hits) — `FSEIMYX`; `FSEISTR`
- `rev96:REVELATION__rev96src/FSE.PAS:L889-898` **`help`** (2 hits) — `FSECMD.ANS`; `FSEPAK`

### `OVL51` (overlay, 5,508 B) → suggested `FILE8`
- `rev96:REVELATION__rev96src/FILE8.PAS:L130-222` **`send1`** (16 hits) — `Tried to add to batch queue while ra`; `Tried to download while ratio out of`
- `rev994:REVELATION__src994s5/FILE8.PAS:L129-232` **`send1`** (8 hits) — `Tried to add to batch queue while ra`; `Tried to download while ratio out of`
- `rev96:REVELATION__rev96src/FILE8.PAS:L223-297` **`receive1`** (12 hits) — `Transfer Unsuccessful.`; `Receiving file(s)...`
- `rev994:REVELATION__src994s5/FILE8.PAS:L233-307` **`receive1`** (6 hits) — `Transfer Unsuccessful.`; `Receiving file(s)...`
- `rev96:REVELATION__rev96src/FILE8.PAS:L67-119` **`ymbadd`** (6 hits) — `To Batch Queue.`; `FBNETINQ`
- `rev96:REVELATION__rev96src/FILE12.PAS:L142-532` **`processhangup`** (2 hits) — `NDAVL4PG`; `FBPINVE`

### `OVL52` (overlay, 9,542 B) → suggested `FILE6`
- `rev96:REVELATION__rev96src/FILE6.PAS:L355-528` **`sprtcl`** (17 hits) — `Is Batch Downloading!`; `Sending File(s)...`
- `rev994:REVELATION__src994s5/FILE6.PAS:L342-808` **`plural`** (3 hits) — `Is Batch Downloading!`; `Sending File(s)...`
- `rev96:REVELATION__rev96src/FILE12.PAS:L142-532` **`processhangup`** (7 hits) — `NDAVL4PG`; `FBBPROTP`
- `rev96:REVELATION__rev96src/FILE6.PAS:L529-572` **`listbatchfiles`** (6 hits) — `<No-Ratio>`; `FBBQHDR`
- `rev96:REVELATION__rev96src/FILE6.PAS:L174-205` **`showprots`** (6 hits) — `FBPRTDES`; `protres`
- `rev994:REVELATION__src994s5/FILE6.PAS:L98-129` **`showprots`** (5 hits) — `protres`; `protsul`

### `OVL53` (overlay, 22,078 B) → suggested `FILE1`
- `rev96:REVELATION__rev96src/FILE1.PAS:L680-977` **`ul`** (36 hits) — `0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ`; `file saved for later resume`
- `rev96:REVELATION__rev96src/FILE1.PAS:L86-155` **`nope`** (21 hits) — `File missing in file list:`; `File Request Of "`
- `rev96:REVELATION__rev96src/FILE1.PAS:L585-679` **`searchb`** (16 hits) — `User entered upload filename "`; `User tried upload "`
- `rev994:REVELATION__src994s5/FILE1.PAS:L736-839` **`searchb`** (7 hits) — `User entered upload filename "`; `User tried upload "`
- `rgy2k:RENEGADE__rgy2ksrc/file1.pas:L614-725` **`searchb`** (5 hits) — `User entered upload filename "`; `; was warned that "`
- `rev96:REVELATION__rev96src/FILE1.PAS:L301-478` **`exitcalled`** (10 hits) — `FBNOVRBS`; `FBVRBHDR`

### `OVL54` (overlay, 26,454 B) → suggested `ARCHIVE`
- `rev96:REVELATION__rev96src/ARCHIVE.PAS:L578-1105` **`cvtfiles`** (67 hits) — `Conversion process ended at`; `Conversion process began at`
- `rev96:REVELATION__rev96src/ARCHIVE.PAS:L1232-1286` **`rezipstuff`** (21 hits) — `Conversion process ended at`; `Conversion process began at`
- `rev994:REVELATION__src994s5/ARCHIVE.PAS:L586-1101` **`cvtfiles`** (12 hits) — `Conversion process ended at`; `Conversion process began at`
- `rev96:REVELATION__rev96src/ARCHIVE.PAS:L1106-1231` **`cvtfiles`** (15 hits) — `Unable to convert "`; `Unable to access "`
- `rev96:REVELATION__rev96src/ARCHIVE.PAS:L47-166` **`arcstuff`** (10 hits) — `: Errors in integrity test`; `: Conversion unsuccessful`
- `rev994:REVELATION__src994s5/ARCHIVE.PAS:L1226-1284` **`rezipstuff`** (5 hits) — `Conversion process ended at`; `Conversion process began at`

### `OVL55` (overlay, 23,293 B) → suggested `NEWFILE1`
- `rev96:REVELATION__rev96src/NEWFILE1.PAS:L500-749` **`listpage`** (29 hits) — `Error deleting "`; `[FILE DELETED]`
- `rev96:REVELATION__rev96src/NEWFILE1.PAS:L41-72` **`pbn`** (12 hits) — `FBCLNO10`; `FBCLNO11`
- `rev96:REVELATION__rev96src/NEWFILE1.PAS:L224-248` **`RedrawCfg`** (12 hits) — `FBCLNO10`; `FBCLNO11`
- `rev96:REVELATION__rev96src/NEWFILE1.PAS:L1090-1158` **`ZIPView`** (10 hits) — `arcview.BAT`; `FBNOFILE`
- `rev96:REVELATION__rev96src/NEWFILE1.PAS:L85-206` **`substone`** (8 hits) — `FBCLISRQ`; `FBCLFREE`
- `rev994:REVELATION__src994s5/NEWFILE1.PAS:L512-740` **`listpage`** (4 hits) — `Error deleting "`; `[FILE DELETED]`

### `OVL56` (overlay, 10,854 B) → suggested `NEWFILE2`
- `rev96:REVELATION__rev96src/NEWFILE2.PAS:L141-465` **`DrawPrompt`** (29 hits) — `verbose.dat`; `Upload of:`
- `rev96:REVELATION__rev96src/NEWFILE2.PAS:L466-608` **`MoveFiles`** (18 hits) — `" From Dir #`; `FBNOMTCF`
- `rev96:REVELATION__rev96src/NEWFILE2.PAS:L26-62` **`creditfile`** (5 hits) — `FBAWARDC`; `FBTAKEAC`
- `rev994:REVELATION__src994s5/NEWFILE2.PAS:L469-625` **`MoveFiles`** (3 hits) — `" From Dir #`; `To Dir #`
- `rev994:REVELATION__src994s5/NEWFILE2.PAS:L141-468` **`DrawPrompt`** (2 hits) — `verbose.dat`; `Upload of:`

### `OVL57` (overlay, 6,389 B) → suggested `MISCX`
- `rev96:REVELATION__rev96src/MISCX.PAS:L140-314` **`logon1st`** (27 hits) — `Purging files in TEMP directories 1,`; `daystart.bat @F @L @B @G @T @R`
- `rev994:REVELATION__src994s5/MISCX.PAS:L140-315` **`logon1st`** (24 hits) — `Purging files in TEMP directories 1,`; `daystart.bat @F @L @B @G @T @R`
- `rgy2k:RENEGADE__rgy2ksrc/maint.pas:L454-622` **`DailyMaint`** (4 hits) — `sysop1.log`; `Keyboard)`
- `rev96:REVELATION__rev96src/MISCX.PAS:L33-102` **`finduser`** (3 hits) — `MSCUNKAG`; `MSCUNKNO`

### `OVL58` (overlay, 15,538 B) → suggested `LOTTERY`
- `rev96:REVELATION__rev96src/LOTTERY.PAS:L431-548` **`verygood`** (22 hits) — `LOTTERY.DAT`; `PLOTTO.MSG`
- `rev96:REVELATION__rev96src/LOTTERY.PAS:L39-78` **`initcards`** (8 hits) — `LTINITD`; `LTBLN11`
- `rev96:REVELATION__rev96src/LOTTERY.PAS:L270-298` **`instantlotto`** (7 hits) — `ILOTTO.MSG`; `LTILMNU`
- `rev96:REVELATION__rev96src/LOTTERY.PAS:L309-424` **`winner`** (7 hits) — `LOTTERY.DAT`; `USER.LST`
- `rev96:REVELATION__rev96src/LOTTERY.PAS:L549-576` **`lotto`** (4 hits) — `GLOTTO.MSG`; `LTFPREM`
- `rev994:REVELATION__src994s5/LOTTERY.PAS:L291-405` **`winner`** (3 hits) — `LOTTERY.DAT`; `USER.LST`

### `OVL59` (overlay, 2,422 B) → suggested `FILE11`
- `rev96:REVELATION__rev96src/FILE11.PAS:L117-143` **`dv`** (7 hits) — `"Upload And Download"`; `"Download Only"`
- `rev96:REVELATION__rev96src/FILE11.PAS:L81-113` **`createtempdir`** (5 hits) — `Created temporary directory #`; `<< Temporary >>`
- `rev994:REVELATION__src994s5/FILE11.PAS:L119-157` **`dd`** (4 hits) — `"Upload And Download"`; `"Download Only"`
- `rev994:REVELATION__src994s5/FILE11.PAS:L80-114` **`createtempdir`** (3 hits) — `Created temporary directory #`; `<< Temporary >>`
- `rgy2k:RENEGADE__rgy2ksrc/file11.pas:L663-691` **`createtempdir`** (3 hits) — `Created temporary directory #`; `<< Temporary >>`
- `rev96:REVELATION__rev96src/FILE11.PAS:L32-80` **`fbasechange`** (4 hits) — `FBLOBASE`; `FBNOTINR`

### `OVL60` (overlay, 2,689 B) → suggested `FILE9`
- `rev96:REVELATION__rev96src/FILE9.PAS:L111-150` **`setdirs`** (3 hits) — `FBBRDYES`; `FBBRDNOT`
- `rev96:REVELATION__rev96src/FILE9.PAS:L52-99` **`dir`** (3 hits) — `FBDIRBB`; `FBDIROF`
- `rev96:REVELATION__rev96src/FILE9.PAS:L100-110` **`dirf`** (2 hits) — `FBRAWDIB`; `FBRAWDIR`
- `rev96:REVELATION__rev96src/FILE9.PAS:L151-159` **`pointdate`** (2 hits) — `FBOKDAT`; `FBPTRDP`

### `OVL61` (overlay, 20,031 B) → suggested `MSG1`
- `rev96:REVELATION__rev96src/MSG1.PAS:L839-1115` **`MsgTotal`** (36 hits) — `-=ACDEHNPQRTZ?\{}`; `DLTEMP.MSG`
- `rev96:REVELATION__rev96src/MSG1.PAS:L295-404` **`IncrementOther`** (12 hits) — `MBNOATPA`; `MBTOOMEM`
- `rev96:REVELATION__rev96src/MSG1.PAS:L1205-1233` **`NewScanAllBoards`** (4 hits) — `NewScan of All Message Boards in Cur`; `NDNEWSAB`
- `rev96:REVELATION__rev96src/MSG1.PAS:L1234-1330` **`MoveMsg`** (6 hits) — `3\REVTMP01.MSG`; `MBMOVPMT`
- `rev96:REVELATION__rev96src/MSG1.PAS:L56-66` **`WhatAnon`** (3 hits) — `"Problemed Person"`; `**Anonymous**`
- `rev994:REVELATION__src994s5/MSG1.PAS:L39-49` **`WhatAnon`** (3 hits) — `"Problemed Person"`; `**Anonymous**`

### `OVL62` (overlay, 3,544 B) → suggested `MSG2`
- `rev96:REVELATION__rev96src/MSG2.PAS:L177-205` **`dv`** (8 hits) — `All posts forced anonymous`; `Anonymous posts allowed`
- `rev994:REVELATION__src994s5/MSG2.PAS:L198-242` **`dd`** (5 hits) — `All posts forced anonymous`; `Anonymous posts allowed`
- `rev96:REVELATION__rev96src/MSG2.PAS:L206-246` **`chbds`** (3 hits) — `MBBRDYES`; `MBBRDNOT`
- `rev96:REVELATION__rev96src/MSG2.PAS:L126-173` **`mbasechange`** (2 hits) — `MBNOTINR`; `MBCHGBAS`
- `rev96:REVELATION__rev96src/MSG2.PAS:L45-125` **`YesNo`** (2 hits) — `MBNOBASE`; `MBALISTO`

### `OVL63` (overlay, 2,796 B) → suggested `EMULATE`
- `rev96:REVELATION__rev96src/EMULATE.PAS:L22-169` **`WriteOSE`** (43 hits) — `OSEDUPAA`; `OSELOGNW`

### `OVL64` (overlay, 1,843 B) → suggested `FILE7`
- `rev96:REVELATION__rev96src/FILE7.PAS:L25-112` **`checkkb`** (7 hits) — `FBAULHDR`; `FBAULCNT`
- `rev96:REVELATION__rev96src/FILE7.PAS:L119-148` **`ckey`** (3 hits) — `FBAULBEG`; `FBNOFILE`

### `OVL66` (overlay, 10,938 B) → suggested `DOORS`
- `rev96:REVELATION__rev96src/DOORS.PAS:L343-420` **`dodoorfunc`** (9 hits) — `Outputting CALLINFO.BBS (Wildcat!) .`; `Outputting SFDOORS.DAT (Spitfire) ..`
- `rev994:REVELATION__src994s5/DOORS.PAS:L343-425` **`dodoorfunc`** (6 hits) — `Outputting CALLINFO.BBS (Wildcat!) .`; `Outputting SFDOORS.DAT (Spitfire) ..`
- `rev96:REVELATION__rev96src/DOORS.PAS:L252-307` **`bo`** (11 hits) — `8  { Databits }`; `12/31/99 23:59`
- `rev994:REVELATION__src994s5/DOORS.PAS:L252-307` **`bo`** (11 hits) — `8  { Databits }`; `12/31/99 23:59`
- `rgy2k:RENEGADE__rgy2ksrc/doors.pas:L271-333` **`bo`** (11 hits) — `8  { Databits }`; `12/31/99 23:59`
- `rev96:REVELATION__rev96src/DOORS.PAS:L86-145` **`write_dorinfo1_def`** (3 hits) — `DORINFO1.DEF`; `BAUD,N,8,1`

### `OVL68` (overlay, 8,064 B) → suggested `FILE0`
- `rev96:REVELATION__rev96src/FILE0.PAS:L269-323` **`whosto`** (17 hits) — `^7Resume Later`; `^9Request File`
- `rev96:REVELATION__rev96src/FILE0.PAS:L153-166` **`baddlpath`** (4 hits) — `Invalid DL Path (file base #`; `FBBDLP`
- `rev96:REVELATION__rev96src/FILE0.PAS:L167-178` **`badulpath`** (2 hits) — `Invalid UL Path (File Base #`; `FBBULP`
- `rev96:REVELATION__rev96src/FILE0.PAS:L472-505` **`verbfileinfo`** (3 hits) — `FBVRBOSE`; `FBVRBNO`
