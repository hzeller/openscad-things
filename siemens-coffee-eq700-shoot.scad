// Extension for the bean-shoot of the Siemens EQ700 coffee machine
// (c) 2026 Henner Zeller <h.zeller@acm.org>
// This work is licensed under CC BY 4.0.

e=0.01;
$fn=90;

height=25;        // height providing the hopper volume. 25mm -> ~1Liter

print_brim=false;

// The actual wall on the machine is 2.7, so me make it a bit smaller
wall=2.4;  // small enough so that the lid holds without grabbing

// Outside perimeter of the hopper.
outer_w=193;
outer_h=201;
radius=15;

lip=4;            // lip sitting in the cavity
lip_offset=3;     // lip start from the outside wall
lip_transition=8; // gradual transition from inside to grip.

module rounded_rectangle(thick=2, r=10, w=200, h=100) {
  hull() {
    translate([-w/2+r, -h/2+r, 0]) cylinder(r=r, h=thick);
    translate([-w/2+r, +h/2-r, 0]) cylinder(r=r, h=thick);
    translate([+w/2-r, -h/2+r, 0]) cylinder(r=r, h=thick);
    translate([+w/2-r, +h/2-r, 0]) cylinder(r=r, h=thick);
  }
}

module offset_block(desc, thick=10, offset=0) {
  ow = outer_w - 2*offset;
  oh = outer_h - 2*offset;
  echo(desc, ow, "x", oh);
  rounded_rectangle(thick=thick, w=ow, h=oh, r=radius - offset);
}

module poke() {
  hull() {
    translate([0, 0, lip_transition]) {
      offset_block("container inner", thick=height+e, offset=wall);
    }
    offset_block("container->lip ", thick=height+e, offset=lip_offset+wall);
  }
  translate([0, 0, -lip-e]) {
    offset_block("lip inner .....", thick=height+e, offset=lip_offset+wall);
  }
}

module top() {
  difference() {
    union() {
      offset_block("container outer", thick=height);
      translate([0, 0, -lip]) offset_block("lip outer .....", thick=lip+e, offset=lip_offset);
    }
    poke();
  }
}

module brim() {
  color("green") difference() {
    offset_block("brim 1", thick=0.2, offset=0);
    translate([0, 0, -0.1]) offset_block("brim 2", thick=0.5, offset=9);
  }
}

top();
if (print_brim) translate([0, 0, height]) brim();
