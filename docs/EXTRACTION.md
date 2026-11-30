# Unpacking 絵合わせ.fmp12 (app0133)

How the FileMaker file was taken apart with the `4dfmp12` skill tooling, and
the three things that do not work out of the box.

## Pipeline

```
fm/絵合わせ.fmp12
  └─ fmp2json  → fmp.json            (layout + schema XML per object)
  └─ container extraction → assets/extracted/, Resources/images/
```

`fmp2json` needs **two arguments** (input file and output directory); a single
argument fails silently.

## 1. Container pictures are stored as segmented chunks

Bitmaps in `.fmp12` container data are not single blobs. Each picture is a
sequence of chunks with code `0x07`:

```
chunk code 0x07 | segment_index (1 byte) | length (2 bytes, big-endian) | ~1000 bytes of data
```

Reassembling by concatenating the chunks **in the order the B-tree returns
them produces corrupt images**. The chunks of one picture can be scattered
across the file, and the B-tree leaf order is not the file order. The fix is
to walk the blocks in **file order** (`file->blocks[]`), collecting each
object's `0x07` segments as they appear, and only then group by
`segment_index`.

## 2. Some blobs end with a header-less zlib tail

A few pictures (obj071/obj081, obj034) end with a raw deflate stream that has
no zlib header. Standard `zlib.decompress` fails on them. Recovery: brute-force
scan with a *primed* decompressor — feed the stream into a
`zlib.decompressobj()` seeded from the last known-good byte offset and try
`decompressobj.decompress(data)` at every candidate start offset until one
yields a plausible image tail. obj071/obj081 recovered at file offset
`0xeb412`, obj034 at `0x5e025`.

## 3. One object is unrecoverable

obj003 could not be reassembled (no complete segment set in the file). It was
abandoned; the port substitutes its role with generated/extracted art.

## What the extraction yielded

- `Resources/images/card1..9.png` — the nine card faces (various sizes, kept
  as-is; the form scales them with `proportionalCenter`).
- `Resources/images/cardBack.png` — the shared card back (368×306).
- `Resources/images/logo.png`, `title.png` — title-screen artwork.
- `Resources/images/icon1.png`, `icon1@2x.png`, `icon2.png` — toolbar icons.
- `fmp.json` — the per-object layout XML used to read positions, fonts,
  colors and the button/script wiring of the original.

## Lessons for future extractions

1. Never trust B-tree order for multi-chunk container data — walk file order.
2. Expect header-less deflate tails; keep a primed-decompressor scanner in
   the toolbox (candidate: a `fmpextract` recipe for the skills repo).
3. Log every object's segment inventory before giving up on an object; a
   missing segment means the block walk missed a block type, not that the
   data is gone.
