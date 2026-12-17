// Magnet V-Wheel — ONE V wrapped around the full rim
// Apex at 0 deg (center of rim), two arms spiral outward toward the edges
// and finish just before coming back around to the start.
// 1/4" (6.35 mm) cube magnets. Print flat (axis vertical). Units: mm.

/* [Magnets] */
mag         = 6.35;  // magnet edge (1/4")
clr         = 0.20;  // pocket clearance per side (0.15 tight, 0.25 glue-in)
depth_extra = 0.20;  // extra pocket depth

/* [V layout] */
pitch       = 10;    // spacing between magnets along each arm (around the rim)
wrap_deg    = 340;   // how far the arms travel before reaching the start (<360 leaves a gap)
apex_mag    = true;  // single magnet at the point of the V
apex_gap    = 1.2;   // wall between the two arms at the start

/* [Wheel] */
diameter    = 152.4; // 6"
width       = 60;    // axial width of wheel (wider = wider V)
edge_wall   = 2.5;   // solid lip beyond outermost pockets
rim_backing = 3;
web         = 5;
bore        = 8.1;   // 8 mm shaft (frame uses 608 bearings + 8 mm rod)
hub_d       = 24;
use_608     = false; // 608 bearing seats both sides
lighten     = 6;

/* [Retaining sleeve] */
part        = "wheel"; // "wheel" | "sleeve" | "test_ring"
sleeve_t    = 1.0;   // sleeve wall (2 perimeters @ 0.4 nozzle; PETG recommended)
sleeve_clr  = 0.15;  // radial clearance sleeve -> rim (0.1 tight, 0.25 loose)
flange_h    = 1.5;   // stop lip at bottom of rim the sleeve seats on
chamfer     = 0.8;   // lead-in on top edge of rim

$fn = 240;

R  = diameter/2;
p  = mag + 2*clr;
pd = mag + depth_extra;
W  = width;
rim_in = R - pd - rim_backing;

arc_len = 2*PI*R * wrap_deg/360;           // travel of each arm along the rim
n_arm   = floor(arc_len / pitch);           // magnets per arm
s0      = apex_mag ? pitch : 0;             // arms start one pitch after apex
z0      = p/2 + apex_gap/2;                // arms start side by side
z_end   = W/2 - edge_wall - p/2;            // axial end of arms
slope   = (z_end - z0) / (arc_len - s0);    // axial rise per mm around
tilt    = atan(slope);

arm_count = apex_mag ? n_arm : n_arm + 1;
echo(str("Magnets per arm = ", arm_count, "   total = ", 2*arm_count + (apex_mag?1:0)));

module pocket(s, z, t) {
    rotate([0,0, s/R*180/PI])
    translate([R - pd/2 + 0.5, 0, z])
    rotate([t,0,0])
    cube([pd + 1, p, p], center=true);
}

module v_track() {
    if (apex_mag) pocket(0, 0, 0);
    for (k = [apex_mag ? 1 : 0 : n_arm]) {
        s = k*pitch;
        z = z0 + (s - s0)*slope;
        if (s <= arc_len) {
            pocket(s,  z,  tilt);
            pocket(s, -z, -tilt);
        }
    }
}

module body() {
    translate([0,0,-W/2]) difference() {
        cylinder(r=R, h=W);
        translate([0,0,-1]) cylinder(r=rim_in, h=W+2);
    }
    translate([0,0,-web/2]) cylinder(r=rim_in+0.5, h=web);
    // sleeve stop lip, flush with the sleeve's outside
    translate([0,0,-W/2]) cylinder(r=R + sleeve_clr + sleeve_t, h=flange_h);
    hub_h = use_608 ? W : max(W*0.6, 10);
    translate([0,0,-hub_h/2]) cylinder(d = use_608 ? 28 : hub_d, h=hub_h);
}

module wheel() {
difference() {
    body();
    v_track();
    cylinder(d=bore, h=W+2, center=true);
    if (use_608) for (m=[0,1]) mirror([0,0,m])
        translate([0,0,W/2-7]) cylinder(d=22.15, h=8);
    if (lighten > 0) {
        hub_r = (use_608 ? 28 : hub_d)/2;
        mid_r  = (rim_in + hub_r)/2;
        hole_d = min((rim_in - hub_r) * 0.6, 2*PI*mid_r/lighten * 0.6);  // keep solid spokes
        for (i=[0:lighten-1]) rotate([0,0,i*360/lighten + 180/lighten])
            translate([(rim_in + hub_r)/2,0,0]) cylinder(d=hole_d, h=web+2, center=true);
    }
    // lead-in chamfer on top outer edge so the sleeve slides on
    translate([0,0,W/2]) rotate_extrude()
        polygon([[R - chamfer, 0.01], [R + 1, 0.01], [R + 1, -chamfer - 1], [R, -chamfer]]);
}
}

module sleeve(h) {
    ri = R + sleeve_clr;
    difference() {
        cylinder(r = ri + sleeve_t, h = h);
        translate([0,0,-0.01]) cylinder(r = ri, h = h + 0.02);
        // inner lead-in at the bottom (slides on first)
        translate([0,0,-0.01]) cylinder(r1 = ri + 0.5, r2 = ri, h = 0.6);
    }
}

if (part == "sleeve") sleeve(W - flange_h - 0.2);
else if (part == "test_ring") sleeve(8);
else wheel();
