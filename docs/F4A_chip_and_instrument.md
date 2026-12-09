# F4A (Famicom 4-bit ADPCM) in Dn-FamiTracker

F4A is a fictional expansion chip: one mono channel, YM2608 ADPCM-B-like playback,
registers `$41E0`-`$41EF`. Module files that enable F4A cannot be opened by builds
without F4A support. Such modules can be exported as NSF (with the sample bank as a
`.pvi` file of the same name next to it) and as NSFP (the NSF and the PVI in one file),
see "NSF export" below. The other export formats refuse them.

## Identifiers

- Expansion chip flag: `SNDCHIP_F4A = 64` (`0x40`)
- Channel: `CHANID_F4A`, the last channel (after the 5B channels)
- Instrument type: `INST_F4A`; only F4A instruments can be used on the F4A channel

## Instrument data

An F4A instrument embeds a complete PVI2 sample bank (the sample file format of the
PC-98 ADPCM players) and selects one entry of it.

Module / `.fti` serialization, in order: sample number (int), Delta-N (int),
pan (int), PVI size (int), PVI bytes.

| Field | Range |
|---|---|
| Sample number | 0-127 |
| Delta-N | 0-65535 (0 = use the default Delta-N stored in the PVI header) |
| Pan | 0-3 (stored and written to the chip, but F4A is mono, so it is inaudible) |
| PVI size | 0x210 - **0x7FFFF** bytes |
| PVI entries | at most 128 |

### Why the PVI size is limited to 0x7FFFF (512 KiB - 1)

This is a limit of the tracker, **not of the F4A chip** (whose address space could
address 2 MiB). It keeps module files readable:

- every PVI is stored inside its own instrument, and all instruments of a module are
  written into one block, which the module reader rejects above 50,000,000 bytes;
  64 instruments of at most 0x7FFFF bytes stay below that;
- a single read from a module block is limited to less than `MAX_BLOCK_SIZE`
  (0x80000 bytes).

For comparison, the YM2608's own ADPCM RAM is 256 KiB. Larger banks have to be split
across instruments.

## NSF export

- F4A is the last channel of the NSF driver, after DPCM (driver variants `F4A` and, together with
  any other expansion chip, `ALLF4A`). The NSF header does not get an expansion bit for it.
  The `ALLF4A` driver keeps its echo buffer in WRAM (`$6000`-`$7FFF`), so the NSF needs a player
  with that WRAM (and an F4A player for the chip).
- The F4A instruments in use must all have the same PVI file (the chip has one sample bank), and
  their sample number must exist in it; otherwise the export stops with an error.
- Each instrument becomes a record with the sample's start and end, the pan register and the
  Delta-N of every note 0..95, calculated with the same formula as the playback in the tracker
  (`D * 2^((note - o5 C) / 12)`, rounded, at most `0xFFFF`).
- The key on, note cut and note release writes are the same as in the tracker playback.
- Effects on the F4A channel: only the song effects (speed, tempo, groove, jump, skip, halt),
  delay (`Gxx`), note cut (`Sxx`) and note release (`Lxx`) are exported. Others are left out
  and a warning is printed to the export log.
- NSF: `name.nsf` + `name.pvi`. NSFP: one file with an `NSF ` chunk and an `F4A ` chunk.
  NSFe, NSF2, NES, BIN, PRG, ASM and custom exporters refuse modules that use F4A.

## Text export / import

```
INSTF4A  <index> <sample> <delta-n> <pan> <pvi size> "<name>"
F4APVI   <index> : <hex bytes, 32 per line>
```

The PVI size declared on the `INSTF4A` line must equal the number of bytes given in the
`F4APVI` lines of that instrument; otherwise the import fails.
