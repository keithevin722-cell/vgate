// V-Gate frame: base with bearing hub + 3 adjustable stator posts (120 deg)
// Each post holds: 1/4" stator magnet, a kick-coil bobbin, and a Hall sensor slot.
// Wheel axis is vertical. Uses two 608 bearings + 8 mm shaft. Units: mm.
// part = "base" | "post" | "bobbin" | "assembly"

part = "assembly";

/* [Must match magnet_v_wheel.scad] */
wheel_d     = 152.4; // 6"
wheel_w     = 60;
wheel_hub_h = 36;     // wheel hub boss height (0.6 * width)
edge_wall   = 2.5;
mag         = 6.35;
clr         = 0.20;

/* [Frame] */
air_gap     = 2;      // nominal gap stator face -> sleeve surface (slot gives +/-4)
sleeve_t    = 1.15;   // sleeve wall + clearance (match magnet_v_wheel.scad)
hub_pad     = 30;     // center pad radius
base_t      = 6;
hub_h       = 30;     // bearing tower height
bearing_od  = 22.15;
bearing_h   = 7;
washer      = 1;      // spacer between tower top and wheel hub
num_posts   = 3;
post_offset = 0;      // extra rotation so posts aren't exactly 120 apart (de-cogging)
post_spread = [0, 0, 0]; // per-post angle tweak (deg)

/* [Post] */
post_depth  = 26;     // radial
post_width  = 56;     // tangential
foot_len    = 16;     // foot behind upright (screws live here)
foot_t      = 6;
slot_len    = 8;      // radial adjustment travel
screw_d     = 3.4;    // M3 clearance
pilot_d     = 2.6;    // M3 self-tap into base (or 4.2 for heat insert)

/* [Coil bobbin] */
coil_offset = 16;     // tangential offset of coil from stator magnet
bob_flange  = 20;
bob_core    = 6.6;    // fits M6 bolt or 6 mm steel rod as core
bob_len     = 14;
bob_hub     = 9;      // core tube OD

$fn = 96;

R        = wheel_d/2;
p        = mag + 2*clr;
wheel_z0 = base_t + hub_h + washer + wheel_hub_h/2 - wheel_w/2; // rim bottom
wheel_zc = wheel_z0 + wheel_w/2;                                  // rim center
z_edge   = wheel_w/2 - edge_wall - p/2;                           // V arm end height
post_h   = wheel_z0 + wheel_w + 3;
face_r   = R + sleeve_t + air_gap;

echo(str("Rim center height = ", wheel_zc, " mm, post height = ", post_h, " mm"));

// ---------- base ----------
module base() {
    difference() {
        union() {
            // spider base: hub disc + one arm per post (fits the print bed better than a full disc)
            cylinder(r=hub_pad, h=base_t);
            for (i=[0:num_posts-1]) rotate([0,0,post_angle(i)]) hull() {
                cylinder(r=hub_pad*0.6, h=base_t);
                translate([face_r - 4, -post_width/2 - 3, 0])
                    cube([post_depth + foot_len + 3, post_width + 6, base_t]);
            }
            cylinder(d=bearing_od + 8, h=base_t + hub_h);
        }
        // bearing seats top & bottom, shaft through
        translate([0,0,-0.01]) cylinder(d=bearing_od, h=bearing_h);
        translate([0,0,base_t + hub_h - bearing_h]) cylinder(d=bearing_od, h=bearing_h + 1);
        cylinder(d=10, h=100, center=true);
        // post screw pilots (two per post, along the radial slot)
        for (i=[0:num_posts-1]) rotate([0,0,post_angle(i)])
            for (t=[-1,1]) translate([face_r + post_depth + foot_len/2, t*post_width*0.3, 0])
                cylinder(d=pilot_d, h=base_t*3, center=true);
        // weight-saving windows in each arm
        for (i=[0:num_posts-1]) rotate([0,0,post_angle(i)])
            hull() for (x=[hub_pad + 12, face_r - 16]) translate([x,0,-1]) cylinder(d=22, h=base_t + 2);
    }
}

function post_angle(i) = i*360/num_posts + post_offset + post_spread[i];

// ---------- post (built at origin, face toward -X, i.e. toward wheel) ----------
module post() {
    difference() {
        union() {
            // foot extends behind the upright
            translate([0, -post_width/2, 0]) cube([post_depth + foot_len, post_width, foot_t]);
            // upright
            translate([0, -post_width/2, 0]) cube([post_depth, post_width, post_h - base_t]);
            // gussets
            for (t=[-1,1]) translate([post_depth - 0.01, t*(post_width/2 - 2) - 2, 0])
                hull() { cube([0.1, 4, post_h*0.5]); cube([foot_len*0.8, 4, foot_t]); }
        }
        // radial adjustment slots: centered screw = air_gap; travel +/- slot_len/2
        for (t=[-1,1]) hull() for (dx=[-slot_len/2, slot_len/2])
            translate([post_depth + foot_len/2 + dx, t*post_width*0.3, -1]) cylinder(d=screw_d, h=foot_t + 2);
        // stator magnet pocket (opens toward wheel)
        translate([-0.01, -p/2, wheel_zc - base_t - p/2]) cube([mag + 0.2, p, p]);
        // coil bobbin socket (core axis points at wheel)
        translate([-0.01, coil_offset, wheel_zc - base_t]) rotate([0,90,0])
            cylinder(d=bob_flange + 0.6, h=bob_len + 0.5);
        // coil lead channel
        translate([bob_len - 1, coil_offset - 2, wheel_zc - base_t]) cube([post_depth, 4, post_h]);
        // Hall sensor slot (TO-92) between magnet and coil, at V-arm-end height
        translate([-0.01, p/2 + 1.2, wheel_zc - base_t + z_edge - 2.25]) cube([3.2, 4.6, 4.5]);
        translate([2, p/2 + 3.5, wheel_zc - base_t + z_edge]) rotate([0,90,0]) cylinder(d=2.5, h=post_depth);
    }
}

// ---------- coil bobbin ----------
module bobbin() {
    difference() {
        union() {
            cylinder(d=bob_flange, h=1.6);
            translate([0,0,bob_len - 1.6]) cylinder(d=bob_flange, h=1.6);
            cylinder(d=bob_hub, h=bob_len);
        }
        cylinder(d=bob_core, h=bob_len*3, center=true);
        // wire start notch
        translate([bob_hub/2 - 0.5, -0.6, -0.1]) cube([bob_flange, 1.2, 1.8]);
    }
}

// ---------- layout ----------
module placed_posts() {
    for (i=[0:num_posts-1]) rotate([0,0,post_angle(i)])
        translate([face_r, 0, base_t]) post();
}

if (part == "base") rotate([0,0,15]) base();   // rotated to fit a 235 mm bed (231 x 231)
else if (part == "post") post();
else if (part == "bobbin") bobbin();
else {
    color("SteelBlue") base();
    color("Orange") placed_posts();
    color("Silver") translate([0,0,-2]) cylinder(d=8, h=wheel_z0 + wheel_w + 6);
    color("LightGray", 0.85) translate([0,0,wheel_zc])
        import("stl/magnet_v_wheel.stl");
    color("White", 0.35) translate([0,0,wheel_zc - wheel_w/2 + 1.5]) import("stl/sleeve.stl");
}
