// Truck load brick — a plain rounded block for a children's toy truck.

/* [Size] */
size_x = 48;    // [10:0.1:100]
size_y = 19.3;  // [10:0.1:100]
size_z = 39.5;  // [10:0.1:100]

/* [Rounding] */
// Radius of every edge and corner
corner_radius = 2.5;  // [0.5:0.5:6]

/* [Hidden] */
$fn = 64;

module rounded_box(size, r) {
    hull()
        for (x = [r, size.x - r], y = [r, size.y - r], z = [r, size.z - r])
            translate([x, y, z]) sphere(r);
}

rounded_box([size_x, size_y, size_z], corner_radius);
