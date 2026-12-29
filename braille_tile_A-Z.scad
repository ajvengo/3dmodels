
/*
Braille Learning Tile A–Z
Original concept inspired by:
"Customizable LEGO compatible Braille Bricks" by Lyl3
https://www.printables.com/model/595238-customizable-lego-compatible-braille-bricks
Licensed under CC BY-SA 4.0:
https://creativecommons.org/licenses/by-sa/4.0/

This is a substantially redesigned parametric implementation:
- portrait 2x4 interlocking-brick-compatible footprint
- 6.4 mm double-height body
- rounded corners
- hemispherical Braille dots
- subtly raised Roboto glyph at bottom
- pronounced rounded wave-and-dot side relief
- generic compatible underside geometry

This derivative is distributed under CC BY-SA 4.0.
*/

// ---------- Customizer ----------
letter = "A";                    // [A,B,C,D,E,F,G,H,I,J,K,L,M,N,O,P,Q,R,S,T,U,V,W,X,Y,Z]
glyph_case = "lower";            // [lower,upper]
show_side_texture = false;      // smooth sides by default
show_underside = true;
show_braille = true;
show_glyph = true;
braille_profile = "intro";       // [intro,standard]

// ---------- Main dimensions ----------
pitch = 8.0;
studs_x = 2;
studs_y = 4;

tile_x = studs_x * pitch - 0.60; // 15.4 mm, leaving a tactile gap on a 16 mm grid
tile_y = studs_y * pitch - 0.60; // 31.4 mm, leaving a tactile gap on a 32 mm grid
tile_h = 6.40;

corner_r = 2.0;

// Bottom cavity / clutch geometry
wall = 1.15;
top_skin = 1.05;
tube_od = 6.45;
tube_id = 4.80;

// Two Braille profiles:
// - intro: enlarged manipulable dots for learning cell positions;
// - standard: reading-size geometry based on Dutch Braille Authority guidance.
dot_base_d = braille_profile == "standard" ? 1.60 : 4.00;
dot_h = braille_profile == "standard" ? 0.60 : 2.00;
dot_pitch_x = braille_profile == "standard" ? 2.50 : 6.00;
dot_pitch_y = braille_profile == "standard" ? 2.50 : 6.00;
braille_center_y = 4.0;

// Visual letter
glyph_font = "Roboto:style=Regular";
glyph_size = 6.2;
glyph_raise = 0.20;             // one typical 0.20 mm FDM layer
glyph_y = -11.2;

// Side emboss.  The relief projects 0.25 mm beyond the nominal body wall,
// keeping the textured envelope at about 15.9 x 31.9 mm.
texture_raise = 0.25;
texture_line_w = 0.50;
texture_dot_d = 0.82;
texture_z = 1.55;

$fn = 48;                       // smoother body corners and Braille hemispheres

// ---------- Braille mapping ----------
function braille(ch) =
    ch=="A" ? [1] :
    ch=="B" ? [1,2] :
    ch=="C" ? [1,4] :
    ch=="D" ? [1,4,5] :
    ch=="E" ? [1,5] :
    ch=="F" ? [1,2,4] :
    ch=="G" ? [1,2,4,5] :
    ch=="H" ? [1,2,5] :
    ch=="I" ? [2,4] :
    ch=="J" ? [2,4,5] :
    ch=="K" ? [1,3] :
    ch=="L" ? [1,2,3] :
    ch=="M" ? [1,3,4] :
    ch=="N" ? [1,3,4,5] :
    ch=="O" ? [1,3,5] :
    ch=="P" ? [1,2,3,4] :
    ch=="Q" ? [1,2,3,4,5] :
    ch=="R" ? [1,2,3,5] :
    ch=="S" ? [2,3,4] :
    ch=="T" ? [2,3,4,5] :
    ch=="U" ? [1,3,6] :
    ch=="V" ? [1,2,3,6] :
    ch=="W" ? [2,4,5,6] :
    ch=="X" ? [1,3,4,6] :
    ch=="Y" ? [1,3,4,5,6] :
    ch=="Z" ? [1,3,5,6] : [];

function lowerglyph(ch) =
    ch=="A" ? "a" : ch=="B" ? "b" : ch=="C" ? "c" : ch=="D" ? "d" :
    ch=="E" ? "e" : ch=="F" ? "f" : ch=="G" ? "g" : ch=="H" ? "h" :
    ch=="I" ? "i" : ch=="J" ? "j" : ch=="K" ? "k" : ch=="L" ? "l" :
    ch=="M" ? "m" : ch=="N" ? "n" : ch=="O" ? "o" : ch=="P" ? "p" :
    ch=="Q" ? "q" : ch=="R" ? "r" : ch=="S" ? "s" : ch=="T" ? "t" :
    ch=="U" ? "u" : ch=="V" ? "v" : ch=="W" ? "w" : ch=="X" ? "x" :
    ch=="Y" ? "y" : ch=="Z" ? "z" : ch;

function dot_x(n) = (n <= 3) ? -dot_pitch_x/2 : dot_pitch_x/2;
function dot_y(n) =
    n==1 || n==4 ? braille_center_y + dot_pitch_y :
    n==2 || n==5 ? braille_center_y :
                    braille_center_y - dot_pitch_y;

// ---------- Geometry helpers ----------
module rounded_rect_2d(w, h, r) {
    hull() {
        for (x=[-w/2+r, w/2-r])
            for (y=[-h/2+r, h/2-r])
                translate([x,y]) circle(r=r);
    }
}

module base_shell() {
    difference() {
        linear_extrude(tile_h)
            rounded_rect_2d(tile_x, tile_y, corner_r);

        // Open cavity from bottom, leaving perimeter wall and top skin.
        if (show_underside)
            translate([0,0,-0.01])
                linear_extrude(tile_h - top_skin + 0.02)
                    rounded_rect_2d(
                        tile_x - 2*wall,
                        tile_y - 2*wall,
                        max(0.5, corner_r-wall)
                    );
    }
}

module clutch_tubes() {
    if (show_underside)
        for (yy=[-8,0,8])
            translate([0,yy,0])
                difference() {
                    cylinder(h=tile_h-top_skin+0.08, d=tube_od);
                    translate([0,0,-0.02])
                        cylinder(h=tile_h-top_skin+0.12, d=tube_id);
                }
}

module rounded_dot(x,y) {
    // Smooth rounded dome. A small overlap fuses the dot securely to the top
    // while preserving the requested visible height above the tile surface.
    overlap = 0.06;
    base_r = dot_base_d/2;
    cap_h = dot_h + overlap;

    intersection() {
        translate([x,y,tile_h-overlap])
            scale([1,1,cap_h/base_r]) sphere(r=base_r);
        translate([x-base_r-0.1, y-base_r-0.1, tile_h-overlap])
            cube([2*base_r+0.2, 2*base_r+0.2, cap_h+0.16]);
    }
}

module braille_dots(ch) {
    if (show_braille) {
    patt = braille(ch);
    for (n=patt)
        rounded_dot(dot_x(n), dot_y(n));
    }
}

module visual_glyph(ch) {
    if (show_glyph)
    translate([0,glyph_y,tile_h-0.15])
        linear_extrude(glyph_raise+0.15)
            text(
                glyph_case=="lower" ? lowerglyph(ch) : ch,
                size=glyph_size,
                font=glyph_font,
                halign="center",
                valign="center"
            );
}

// Rounded capsules form flowing, printable wave lines.  Sphere centres sit on
// the body wall, so every line is strongly fused to the shell while its crest
// projects by exactly texture_raise.
module texture_xwall_seg(xside, y1, z1, y2, z2) {
    hull() {
        translate([xside, y1, z1]) sphere(r=texture_line_w/2, $fn=32);
        translate([xside, y2, z2]) sphere(r=texture_line_w/2, $fn=32);
    }
}

module texture_ywall_seg(yside, x1, z1, x2, z2) {
    hull() {
        translate([x1, yside, z1]) sphere(r=texture_line_w/2, $fn=32);
        translate([x2, yside, z2]) sphere(r=texture_line_w/2, $fn=32);
    }
}

function long_wave_z(track, i, side) =
    0.62 + track*0.98 + 0.48*sin(i*27.5 + track*73 + side*19);

function short_wave_z(track, i, side) =
    0.62 + track*0.98 + 0.48*sin(i*33.5 + track*61 - side*23);

// Pronounced tactile motif inspired by the reference render: one central
// smooth wave and rounded convex dots on every vertical side.
module side_texture() {
    if (show_side_texture) {
        wave_r = texture_line_w/2;
        dot_r = texture_dot_d/2;

        // Position the primitive centres so their outer crests project by the
        // requested amount and their inner halves overlap the body securely.
        x_wave = tile_x/2 + texture_raise - wave_r;
        y_wave = tile_y/2 + texture_raise - wave_r;
        x_dot  = tile_x/2 + texture_raise - dot_r;
        y_dot  = tile_y/2 + texture_raise - dot_r;

        // Long sides: one central sinusoidal band.
        for (sx=[-1,1]) {
            track = 1;
            for (i=[0:23])
                texture_xwall_seg(
                    sx*x_wave,
                    -12 + i,
                    long_wave_z(track, i, sx),
                    -12 + (i+1),
                    long_wave_z(track, i+1, sx)
                );

            // Alternating beads complement the central wave.
            for (i=[0:3])
                translate([
                    sx*x_dot,
                    -9 + i*6,
                    i%2 == 0 ? 1.12 : 2.08
                ]) sphere(r=dot_r, $fn=32);
        }

        // Short sides: one matching wave continues the motif around the tile.
        for (sy=[-1,1]) {
            track = 1;
            for (i=[0:15])
                texture_ywall_seg(
                    sy*y_wave,
                    -5.5 + i*0.6875,
                    short_wave_z(track, i, sy),
                    -5.5 + (i+1)*0.6875,
                    short_wave_z(track, i+1, sy)
                );

            for (i=[0:2])
                translate([
                    -3.7 + i*3.7,
                    sy*y_dot,
                    i%2 == 0 ? 1.18 : 2.05
                ]) sphere(r=dot_r, $fn=32);
        }
    }
}

module tile(ch=letter) {
    union() {
        base_shell();
        clutch_tubes();
        braille_dots(ch);
        visual_glyph(ch);
        side_texture();
    }
}

tile(letter);
