# Revelation BBS v0.96b4

## What This Is

Complete, byte-exact 16-bit MS-DOS Turbo Pascal source reconstruction of **Revelation BBS v0.96b4** (`REVELATE.EXE` + `REVELATE.OVR`, 92/92 units). The rebuilt binaries are 100% SHA-256 bit-identical to the original release.

## Repository Layout

- `src/` — Reconstructed Turbo Pascal 7.0 source files (`.PAS` / `.INC`) and linked `.OBJ` helpers (`FASTOUT.OBJ`, `SPAWNP.OBJ`, `TMPCOM.OBJ`).
- `BUILD.BAT` — Standalone MS-DOS / FreeDOS / DOSBox build script (outputs to `BUILD\`).
- `docs/` — Reconstruction documentation (`UNIT_MAP.md`, `LINEAGE_MAP.md`).
- `re/` — Reverse-engineering metadata (`units.toml`, `symbols.toml`, `dseg.toml`).
- `exhume.toml` & `matched.txt` — Automated verification configuration and matched unit list.

## Toolchain
- **Compiler:** Borland Turbo Pascal 7.0 (Oct 5, 1992 build, `TPC.EXE` + `TURBO.TPL`)
- **Switches:** `/GD /L /B /$D- /$G+ /$O+ /$V-`

## Building Under DOS
Ensure Turbo Pascal 7.0 (`TPC.EXE` and `TURBO.TPL`) is on your `PATH` (or set `TPC=C:\TP7\TPC.EXE`), then run from this directory:

```dos
BUILD.BAT
```

Outputs are written to `BUILD\REVELATE.EXE` and `BUILD\REVELATE.OVR` (or pass a custom output directory: `BUILD.BAT OUT`).

## Verification (`cmp -s 0`)
Both rebuilt binaries are 100% SHA-256 bit-identical to the original release:

| Binary | Size | SHA-256 | Status |
|---|---:|---|---|
| `REVELATE.EXE` | 143,168 B | `eca1b1d2398b2fd078c1b912ae9c09d73032f37f9e1901e96cd88cd49cbb4c5e` | **Byte-exact (`cmp -s 0`)** |
| `REVELATE.OVR` | 612,818 B | `c21252821a50eb11a9dcd4d03c8e9e46224813f0f128a03f26f94956a76e89c8` | **Byte-exact (`cmp -s 0`)** |

## Documentation
- [docs/UNIT_MAP.md](docs/UNIT_MAP.md)
- [docs/LINEAGE_MAP.md](docs/LINEAGE_MAP.md)

## Running the Rebuilt Binaries

The original DOS distribution archive (`rev96b4.zip` (579,907 B)) is attached to this repository's **GitHub Releases** so you have all default menus, data files, ANSI screens, and documentation needed to run the BBS. Extract the original archive into a DOS / DOSBox directory and replace the `.EXE` / `.OVR` files with the freshly compiled binaries from `BUILD\`.

## Lineage & Source Provenance

- **BBS Lineage:** WWIV / Telegard / Renegade lineage (`WWIV -> Telegard 2.5 -> Renegade -> Revelation BBS`)
- **Surviving Original / Donor Source:** Partial surviving Revelation source (`rev96src`, `rev994`) plus ancestor source (`Renegade Y2K`, `Telegard 2.5`)
- **Original vs. Reconstructed Coverage:** 75 / 91 units (**82.4%**) match surviving Revelation / Renegade-lineage source; the remaining 16 / 91 units (**17.6%**) were reconstructed directly from the v0.96b4 binary (see [`docs/LINEAGE_MAP.md`](docs/LINEAGE_MAP.md) for the full unit-by-unit breakdown).

## Preservation & Rights Disclaimer

I claim **no ownership, copyright, or rights of any kind** over this software or this reconstructed source code. All rights remain with the original author(s) and rights holder(s).

This full decompilation is shared solely for historical preservation, education, bug fixing, and keeping decades-old software running on modern systems where the original source code is no longer publicly available. With modern LLMs, anyone can already decompile legacy binaries like this on their own—by sharing the finished reconstruction, I hope to save others from repeating the exact same compute-heavy experiments, wasting time, money, and electricity, and driving up power and GPU prices for everyone else.

- **If you are the original rights holder and lost your source code:** You are completely free to take this reconstruction and make it your own.
- **If you are the original rights holder and do not want this code hosted here:** Please contact me and I will gladly remove the reconstructed source code right away. If removed, I will replace it with a deterministic decompiler and script pipeline so that anyone who already owns an original binary can regenerate the code locally without needing an LLM—avoiding the wasted power, money, time, and hardware/energy cost of repeating the work.
