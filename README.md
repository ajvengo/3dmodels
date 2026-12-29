# 3D models

OpenSCAD models for 3D printing: LEGO-compatible Braille bricks and tiles, a toy truck block and an ironing calibration plate.

Exported STLs are not stored here. Regenerate them from the sources as shown below.

| Source | Model |
|---|---|
| `LEGOBrailleBricks-v1p0.scad` | Set of 4×2 Braille bricks made from a string of letters |
| `braille_tile_A-Z.scad` | One rounded 2×4 Braille tile per letter ([details](braille_tile_A-Z.README.md)) |
| `truck_load_brick.scad` | Plain rounded block for a toy truck |
| `ironing_calibration.scad` + `.py` | 6×6 ironing speed/flow test plate for OrcaSlicer |

## Requirements

- [OpenSCAD](https://openscad.org/). The commands were tested with 2026.09.22 on macOS.
- Python 3 for the ironing plate only.
- Roboto Regular installed as a system font, for the Braille tiles only. Without it, OpenSCAD silently uses another font for the letter. The other models use the bundled `Roboto-Black.ttf`.

Run everything from the repository root, in bash or zsh:

```sh
OPENSCAD=/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD
```

A good render ends with `Status: NoError`. You can also open any `.scad` in OpenSCAD and change its parameters in the Customizer.

## Braille bricks

```sh
"$OPENSCAD" --export-format binstl -o Braille-Vowels.stl -D 'letter_set="Vowels"' LEGOBrailleBricks-v1p0.scad
"$OPENSCAD" --export-format binstl -o Braille-Consonants.stl -D 'letter_set="Consonants"' LEGOBrailleBricks-v1p0.scad
```

For your own text, use `^` to start a new column. Each uppercase letter adds a capital-prefix brick:

```sh
"$OPENSCAD" --export-format binstl -o custom.stl -D 'letter_set="Custom"' -D 'custom_letters="hello^world"' LEGOBrailleBricks-v1p0.scad
```

## Braille tiles

All letters in both profiles: `intro` (large dots for learning positions) and `standard` (reading size).

```sh
mkdir -p tiles
for profile in intro standard; do
  for letter in {A..Z}; do
    "$OPENSCAD" --export-format binstl -o "tiles/braille_tile_${letter}_${profile}.stl" \
      -D "letter=\"$letter\"" -D "braille_profile=\"$profile\"" braille_tile_A-Z.scad
  done
done
```

The fit depends on the printer, so test A, B and C before printing the whole alphabet.

## Truck blocks

```sh
"$OPENSCAD" --export-format binstl -o truck_load_brick.stl truck_load_brick.scad
```

The blocks in `truck_load_brick_set.3mf` (1 × 80 mm, 4 × 48 mm, 4 × 29 mm) and the cube in `cube_25_x10.3mf` are the same shape in other sizes:

```sh
for x in 80 48 29; do
  "$OPENSCAD" --export-format binstl -o "brick_${x}x40.stl" -D size_x=$x -D size_y=40 -D size_z=19.7 truck_load_brick.scad
done
"$OPENSCAD" --export-format binstl -o cube_25.stl -D size_x=25 -D size_y=25 -D size_z=25 truck_load_brick.scad
```

## Ironing calibration plate

```sh
python3 ironing_calibration.py
```

This writes `ironing_calibration.3mf`, where each pad has its own ironing speed and flow. Do not export the `.scad` directly: those settings would be lost. The script expects OpenSCAD at the macOS path above; change `OPENSCAD` in the script if yours is elsewhere.

## OrcaSlicer projects

The other `.3mf` files are ready-to-print OrcaSlicer projects for a Bambu Lab P2S. They hold plate layouts and print settings, which the commands above do not recreate. To rebuild one, import the STLs into OrcaSlicer and set the layout and settings by hand:

| Project | Contents | Main settings |
|---|---|---|
| `Braille-Vowels.3mf` | 10 of each vowel brick | 0.16 mm High Quality, filament change at 3.4 mm |
| `truck_load_brick.3mf` | 1 block, laid flat | 0.20 mm High Quality, 51% grid infill |
| `truck_load_brick_set.3mf` | 9 blocks, laid flat | 0.20 mm High Quality, 51% grid infill |
| `cube_25_x10.3mf` | 10 cubes | 0.20 mm High Quality, 25% grid infill |

## License

- `LEGOBrailleBricks-v1p0.scad` is based on [LEGO Braille Bricks](https://www.printables.com/model/595238) by Lyl3, CC BY-SA (its header says 3.0).
- `braille_tile_A-Z.scad` is CC BY-SA 4.0, see [attribution](braille_tile_A-Z.LICENSE_ATTRIBUTION.txt).

LEGO is a trademark of the LEGO Group, which does not sponsor or endorse these models.
