// ============================================================
//  Air-Quality Sensor Enclosure  —  12 x 8 x 5 cm
//  ESP32 + MQ-135 + DHT11 on 7x9 cm perfboard
//  Part 1: front shell (white)   — print FRONT FACE DOWN
//  Part 2: back plate (dark grey) — print FLAT, standoffs up
//  Select part:  part = "shell" | "back" | "both" (preview)
// ============================================================
part = "both";

// ---------- Outer size (mm) ----------
W = 120;        // width
H = 80;         // height
D = 50;         // total depth (shell + back plate)
R = 8;          // corner radius
wall = 2.2;     // wall thickness
back_t = 3;     // back plate thickness
shell_d = D - back_t;
tol = 0.3;      // fit clearance

// ---------- Screws / inserts (M3) ----------
boss_d = 8;     boss_in = 7;        // boss Ø and inset of centre from outer edge
insert_d = 4.0; insert_depth = 7;   // M3 heat-set insert hole (use 2.6 for self-tapping)
screw_d = 3.4;  head_d = 6.2;       // back-plate clearance + countersink

// ---------- Perfboard 7x9 ----------
pcb_w = 90; pcb_h = 70;
pcb_hole_inset = 3;                 // measure your board! hole centre from edge
standoff_h = 5; standoff_d = 6.5; standoff_hole = 2.6;

// ---------- Front LED light bar ----------
led_x = 32; led_y_from_top = 24; led_len = 14; led_w = 3;
led_skin = 0.6;     // 0.6 = thin glowing skin (diffuser). set 0 for open slot

// ---------- Front diagonal vents (bottom-right) ----------
fv_n = 6; fv_len = 24; fv_w = 3; fv_pitch = 6.5; fv_angle = -35;
fv_cx = 92; fv_cy = 27;             // centre of vent group (from bottom-left)

// ---------- Side vents (right side, upper) ----------
sv_n = 6; sv_len = 26; sv_w = 2.5; sv_pitch = 5;
sv_z0 = 6;  sv_y0 = 44;             // from front face / from bottom
left_vents = false;                 // true = mirror on left side for cross-flow

// ---------- USB / cable slot (bottom wall) ----------
usb_x = 30; usb_w = 13; usb_h = 7;  // centre x from left, slot size

$fn = 64;

// ============================================================
module rrect(w,h,r,t) {
    hull() for (x=[r,w-r], y=[r,h-r]) translate([x,y,0]) cylinder(r=r,h=t);
}
module corners(inset) { for (x=[inset,W-inset], y=[inset,H-inset]) translate([x,y,0]) children(); }

module slot(len,w) {   // rounded slot centred at origin, along X
    hull() for (s=[-1,1]) translate([s*(len-w)/2,0,0]) circle(d=w);
}

// ---------------- SHELL (front face at z=0) ----------------
module shell() {   // mirrored so the layout reads correctly when viewed from the front
  translate([W,0,0]) mirror([1,0,0])
    difference() {
        union() {
            difference() {
                hull() {   // 1 mm chamfer on front edge
                    translate([1,1,0]) rrect(W-2,H-2,R-1,0.01);
                    translate([0,0,1]) rrect(W,H,R,shell_d-1);
                }
                translate([wall,wall,wall]) rrect(W-2*wall,H-2*wall,R-wall,shell_d);
            }
            corners(boss_in) cylinder(d=boss_d,h=shell_d);
        }
        // insert holes in bosses
        corners(boss_in) translate([0,0,shell_d-insert_depth]) cylinder(d=insert_d,h=insert_depth+1);
        // LED light bar
        translate([led_x, H-led_y_from_top, led_skin])
            linear_extrude(wall+1) slot(led_len, led_w);
        // front diagonal vents
        translate([fv_cx, fv_cy, -1]) rotate(fv_angle)
            for (i=[0:fv_n-1]) translate([0,(i-(fv_n-1)/2)*fv_pitch,0])
                linear_extrude(wall+2) slot(fv_len, fv_w);
        // right side vents
        side_vents(W-wall-1);
        if (left_vents) side_vents(-1);
        // USB slot, bottom wall at back edge
        translate([usb_x-usb_w/2, -1, shell_d-usb_h]) cube([usb_w, wall+2, usb_h+1]);
    }
}
module side_vents(x) {
    for (i=[0:sv_n-1])
        translate([x, sv_y0+i*sv_pitch, sv_z0+sv_len/2]) rotate([0,90,0])
            linear_extrude(wall+2) slot(sv_len, sv_w);
}

// ---------------- BACK PLATE ----------------
module back() {
    lip_h = 3; lip_t = 1.2;
    difference() {
        union() {
            rrect(W,H,R,back_t);
            // locating lip, kept clear of the corner bosses
            difference() {
                translate([wall+tol,wall+tol,0]) rrect(W-2*(wall+tol),H-2*(wall+tol),R-wall,back_t+lip_h);
                translate([wall+tol+lip_t,wall+tol+lip_t,0]) rrect(W-2*(wall+tol+lip_t),H-2*(wall+tol+lip_t),R-wall-lip_t,back_t+lip_h+1);
                translate([0,0,-1]) corners(boss_in) cylinder(r=boss_d/2+2,h=50);
                translate([W-usb_x-usb_w/2-1,-1,back_t]) cube([usb_w+2,10,lip_h+1]); // USB clearance
            }
            // perfboard standoffs
            translate([(W-pcb_w)/2,(H-pcb_h)/2,0])
                for (x=[pcb_hole_inset,pcb_w-pcb_hole_inset], y=[pcb_hole_inset,pcb_h-pcb_hole_inset])
                    translate([x,y,0]) cylinder(d=standoff_d,h=back_t+standoff_h);
        }
        // standoff pilot holes
        translate([(W-pcb_w)/2,(H-pcb_h)/2,1])
            for (x=[pcb_hole_inset,pcb_w-pcb_hole_inset], y=[pcb_hole_inset,pcb_h-pcb_hole_inset])
                translate([x,y,0]) cylinder(d=standoff_hole,h=50);
        // screw holes + countersink (countersink on outside, z=0)
        corners(boss_in) {
            translate([0,0,-1]) cylinder(d=screw_d,h=20);
            translate([0,0,-0.01]) cylinder(d1=head_d,d2=screw_d,h=(head_d-screw_d)/2);
        }
        // two keyhole wall-mount slots
        for (x=[W/2-30, W/2+30]) translate([x,H-22,-1]) {
            cylinder(d=8,h=back_t+2);
            translate([-2,0,0]) cube([4,8,back_t+2]);
            translate([0,8,0]) cylinder(d=4,h=back_t+2);
        }
    }
}

// ---------------- OUTPUT ----------------
if (part=="shell") shell();
else if (part=="back") back();
else {
    color("white") shell();
    color("dimgray") translate([0,H+15,0]) back();
}
