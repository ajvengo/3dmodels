# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

OpenSCAD models for 3D printing, mainly LEGO-compatible Braille bricks/tiles. No build system, no tests — the "build" is exporting STL/3MF from OpenSCAD. Two independent Braille models:

- `LEGOBrailleBricks-v1p0.scad` — fork of Lyl3's "LEGO Braille Bricks" (Thingiverse 6237635 / Printables 595238, CC BY-SA). Renders a *set* of 4x2 plate-height bricks from a string. `Braille-Vowels.3mf` is an OrcaSlicer project with 10 copies of each vowel, tuned filament presets and a filament change at z = 3.4 mm.
- `braille_tile_A-Z.scad` — a separate rewrite (CC BY-SA 4.0): one rounded 2x4, 6.4 mm tile per letter, with `intro` (4 mm dots, 6 mm pitch, for learning positions) and `standard` (1.6 × 0.6 mm dots, 2.5 mm pitch, reading size) profiles. `braille_tile_A-Z.README.md` and `braille_tile_A-Z.LICENSE_ATTRIBUTION.txt` come from the deleted v13 release archive, so the STL directories the README mentions are not in the repo.

`ironing_calibration.scad` is unrelated to Braille: a 6×6 ironing speed/flow test plate modelled on the QD3D "Ironing calibration" print. Build it only with `python3 ironing_calibration.py`, which repacks OpenSCAD's lazy-union output into one OrcaSlicer object whose parts carry per-pad `ironing_speed`/`ironing_flow` (separate objects trigger Orca's "objects too close" collision warning). The main model must not carry an `Application` = BambuStudio tag — then Orca requires a full `project_settings.config`. Verify with the Orca CLI (it drops a `00000.log` into the current directory): `/Applications/OrcaSlicer.app/Contents/MacOS/OrcaSlicer --info ironing_calibration.3mf` (expect 37 parts); slicing needs `--load-settings "machine.json;process.json" --arrange 0` (arrange rotates the plate).

`truck_load_brick.scad` is also unrelated: a plain rounded block (`size_x/y/z`, `corner_radius`) for a toy truck. `truck_load_brick.3mf` holds the `.scad` default size laid flat (48 × 39.5 × 19.3 mm). `truck_load_brick_set.3mf` holds different sizes, also laid flat: 80, 48 and 29 mm long, each 40 × 19.7 mm (1, 4 and 4 copies). These two and `cube_25_x10.3mf` (ten 25 mm cubes, no `.scad` of their own) are OrcaSlicer projects with their own print settings; no script here regenerates them.

## Rendering (headless)

OpenSCAD CLI: `/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD` (not on `PATH`). Override Customizer variables with `-D`; string values need inner quotes. Renders take well under a second. Keep `--export-format binstl`: the default is ASCII, over 5× larger.

```sh
OPENSCAD=/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD
"$OPENSCAD" --export-format binstl -o Braille-Vowels.stl     -D 'letter_set="Vowels"'     LEGOBrailleBricks-v1p0.scad
"$OPENSCAD" --export-format binstl -o Braille-Consonants.stl -D 'letter_set="Consonants"' LEGOBrailleBricks-v1p0.scad
"$OPENSCAD" --export-format binstl -o out.stl -D 'letter_set="Custom"' -D 'custom_letters="Braille^Bricks"' LEGOBrailleBricks-v1p0.scad
"$OPENSCAD" --export-format binstl -o braille_tile_A_intro.stl -D 'letter="A"' -D 'braille_profile="intro"' braille_tile_A-Z.scad
```

A successful render ends with `Status: NoError` and "Top level object is a 3D object (manifold)" — that is the only verification available; check it after geometry changes. Files that can be regenerated (`*.stl`, `ironing_calibration.3mf`) are gitignored; do not commit them. The remaining `.3mf` files are kept because their print settings exist nowhere else.

## LEGOBrailleBricks-v1p0.scad architecture

- Customizer sections (`/* [Basic Parameters] */`, `/* [Hidden] */`, …) and `// [min:step:max]` / `// [a,b]` trailing comments are OpenSCAD Customizer metadata — keep that format when adding parameters.
- `letter_set` selects `vowel_letters`, `consonant_letters` or `custom_letters` into `brick_letters`. `^` starts a new column of bricks.
- `charIDs` (a string) and `brailleAlphabet` (a list) are **parallel arrays indexed by position**: `search(char, charIDs)` gives the index into `brailleAlphabet`. They must be edited in lockstep. `makeBricks` hard-codes index ranges `53..62` as the digits (for number-prefix handling) — inserting rows before the digits breaks that.
- `brailleAlphabet` rows: `[single label, both-mode label, prefix index into braillePrefixes (0 none, 1 Cap, 2 Num, 3 #), 6-dot pattern]`. `text_mode` (0/1) picks label column. Uppercase input emits a Cap-prefix brick; lowercase does not.
- Dot pattern entries are standard Braille dots 1–6 in order, laid out as `studPattern[x+3*y]` (x = 3 positions along the brick length, y = 2 columns); dots are `braillePimple()` ellipsoidal domes sized from `STUD_DIAMETER`/`STUD_HEIGHT`.
- `makeBricks` is recursive over the string (OpenSCAD has no mutable loops); for Thingiverse Customizer compatibility, `ord` is deliberately avoided and ×/÷ are written as `chr(215)`/`chr(247)`, never as literals (even in comments).
- Font: `use <Roboto-Black.ttf>` loads the TTF from the repo root, so it must stay next to the `.scad` (`ironing_calibration.scad` needs it too). Without it, labels silently render in a fallback font.

## braille_tile_A-Z.scad notes

- Braille mapping here uses standard dot numbers 1–6 via `braille(ch)`, positioned by `dot_x`/`dot_y`. Only A–Z.
- Glyph font is `Roboto:style=Regular` from **system fonts**, which is not installed on this machine; OpenSCAD silently falls back to another font without warning. Install Roboto (or point `glyph_font` at the bundled Roboto Black with `use <Roboto-Black.ttf>`) before exporting release STLs.
- Fit (`tile_x/y`, `tube_od/id`) is printer-dependent; `braille_tile_A-Z.README.md` advises test-printing A/B/C before a full alphabet.
- Keep the CC BY-SA attribution header in both files — they are derivatives of Lyl3's work.
