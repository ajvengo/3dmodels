# Braille Learning Tile A–Z — dual Braille profiles

## Default geometry
- Footprint: 15.4 × 31.4 mm body
- Body height: 6.4 mm
- Rounded corner radius: 2.0 mm
- Braille profile `intro`: 4.0 mm base diameter, 2.0 mm height, 6.0 mm pitch
- Braille profile `standard`: 1.6 mm base diameter, 0.6 mm height, 2.5 mm pitch
- Visual glyph: Roboto Regular, raised 0.20 mm
- Side texture: disabled by default; all four vertical sides are smooth
- High-resolution geometry: body curves and Braille hemispheres use 48 segments
- Underside: generic compatible clutch tubes

## OpenSCAD
Open `braille_tile_A-Z.scad` and set:
    letter = "A";
to any A–Z.

Choose the dot profile with:
    braille_profile = "intro";
or:
    braille_profile = "standard";

Set:
    glyph_case = "lower";
or:
    glyph_case = "upper";

The model uses the installed system font:
    Roboto:style=Regular

## STL files
The `STL_intro` and `STL_standard` directories each contain one
precision-preserving ASCII STL for every English letter A–Z.

## Important fit note
FDM interlocking fit depends strongly on printer, filament, line width and XY compensation.
Before printing the complete alphabet, test A/B/C and adjust:
- `tile_x`, `tile_y`
- `tube_od`, `tube_id`
- slicer XY / hole compensation

## Braille note
The intro profile teaches dot positions on a manipulable tile and is not intended
to reproduce reading-size Braille. The standard profile follows a 2.5 mm grid
with 1.6 mm x 0.6 mm rounded dots for fingertip-reading practice.

See braille_tile_A-Z.LICENSE_ATTRIBUTION.txt for CC BY-SA 4.0 attribution.

## Tile spacing
On a 16 × 32 mm placement grid, the smooth nominal body walls leave an
approximately 0.6 mm gap between adjacent tiles.
