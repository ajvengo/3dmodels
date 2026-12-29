/*
Ironing calibration plate: a grid of pads, one per (speed, flow) pair, on a
labelled foundation plate, plus a small non-ironed reference pad in the
top-left corner. Dimensions follow the QD3D "Ironing calibration" model
(20 mm pads, 1 mm gaps, 13 mm label bands, title tabs), grown to 6x6.

Top-level objects, in export order (see object_names):
  "plate"          - foundation, labels, title tabs and corner pad;
  "<speed>_<flow>" - one per grid pad, from the bed (z = 0) to the top,
                     standing in a matching hole in the foundation.
Export with ironing_calibration.py: it packs them as parts of one OrcaSlicer
object and gives every pad part its own ironing speed/flow.
*/

use <Roboto-Black.ttf>

/* [Grid] */
// Ironing speed per column, left to right (mm/s)
speeds = [40, 45, 50, 55, 60, 65];
// Ironing flow per row, top to bottom (%)
flows = [10, 12, 14, 16, 18, 20];
pad = 20;            // [5:0.1:50]
gap = 1;             // [0.2:0.1:5]
corner_pad = 10;     // [2:0.1:20]

/* [Heights] */
base_h = 1;          // [0.2:0.1:5]
pad_h = 1;           // [0.2:0.1:5]
label_h = 1;         // [0.2:0.1:5]

/* [Labels] */
speed_title = "speed (mm/s)";
flow_title = "flow (%)";
value_size = 5.5;    // [3:0.5:12]
title_size = 4;      // [3:0.5:12]

/* [Plate] */
margin = 3;          // [1:0.5:10]
label_band = 13;     // [5:0.5:20]
corner_r = 5;        // [0:0.5:10]
// How far the title tabs stick out of the plate
tab_h = 6.5;         // [3:0.5:15]
speed_tab_len = 36;  // [10:1:120]
flow_tab_len = 24;   // [10:1:120]

/* [Hidden] */
font = "Roboto:style=Black";
tab_r = 1;
fudge = 0.01;
$fn = 48;

pitch = pad + gap;
cols = len(speeds);
rows = len(flows);
grid_w = cols*pad + (cols-1)*gap;
grid_h = rows*pad + (rows-1)*gap;

plate_w = label_band + grid_w + margin;
plate_h = margin + grid_h + label_band;

grid_x0 = label_band;
grid_y0 = margin;
grid_y1 = grid_y0 + grid_h;

function col_x(c) = grid_x0 + c*pitch + pad/2;
function row_y(r) = grid_y1 - r*pitch - pad/2;   // row 0 is the top row
// Corner pad sits one gap diagonally off the grid's top-left corner.
corner_c = [grid_x0 - gap - corner_pad/2, grid_y1 + gap + corner_pad/2];

module rounded_rect(w, h, r) {
  if (r > 0)
    offset(r) offset(-r) square([w, h]);
  else
    square([w, h]);
}

module label(t, size, pos, angle=0) {
  translate([pos[0], pos[1], base_h-fudge]) rotate(angle)
    linear_extrude(label_h+fudge)
      text(t, font=font, size=size, halign="center", valign="center");
}

// 3MF object names in export order; read by ironing_calibration.py.
echo(object_names = concat(["plate"],
  [for (c = [0:cols-1], r = [0:rows-1]) str(speeds[c], "_", flows[r])]));

// Foundation with holes where the pads stand, labels, tabs and corner pad.
color("LightGray") {
  difference() {
    linear_extrude(base_h) {
      rounded_rect(plate_w, plate_h, corner_r);
      // Title tabs overlap the plate by 2*tab_r so their inner corners vanish.
      translate([grid_x0, plate_h - 2*tab_r])
        rounded_rect(speed_tab_len, tab_h + 2*tab_r, tab_r);
      translate([-tab_h, grid_y1 - flow_tab_len])
        rounded_rect(tab_h + 2*tab_r, flow_tab_len, tab_r);
    }
    translate([0, 0, -fudge]) linear_extrude(base_h+2*fudge)
      for (c = [0:cols-1], r = [0:rows-1])
        translate([col_x(c), row_y(r)]) square(pad, center=true);
  }

  translate([corner_c[0], corner_c[1], base_h-fudge + (pad_h+fudge)/2])
    cube([corner_pad, corner_pad, pad_h+fudge], center=true);

  for (c = [0:cols-1])
    label(str(speeds[c]), value_size, [col_x(c), grid_y1 + label_band/2]);
  for (r = [0:rows-1])
    label(str(flows[r]), value_size, [label_band/2, row_y(r)]);

  label(speed_title, title_size, [grid_x0 + speed_tab_len/2, plate_h + tab_h/2 - 0.5]);
  label(flow_title, title_size, [-tab_h/2 + 0.5, grid_y1 - flow_tab_len/2], 90);
}

// Pads: separate top-level objects, full height from the bed. Iteration
// order must match object_names above.
for (c = [0:cols-1], r = [0:rows-1])
  color("Gainsboro") translate([col_x(c), row_y(r), (base_h+pad_h)/2])
    cube([pad, pad, base_h+pad_h], center=true);
