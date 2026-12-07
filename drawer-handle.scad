use <bezier.scad>

$fn=120;
e=0.01;

finger_dia=20;
fingers=3;
front_slope=5;

module draw_fingers() {
  module finger() {
    hull() {
      sphere(r=finger_dia/2);
      translate([0, 0, -30]) cylinder(r=finger_dia/2, h=e);
    }
  }

  translate([-0.75 * finger_dia, 0, 0]) finger();
  finger();
  translate([+0.75 * finger_dia, 0, 0]) finger();
}

module rounded_handle(wide=52, front_thick=finger_dia+1) {
  r=front_thick/2;
  hull() {
    translate([-wide/2+r, 0, 0]) sphere(front_thick/2);
    translate([+wide/2-r, 0, 0]) sphere(front_thick/2);
  }
}

module handle(wide=40, front_thick=finger_dia+1, bottom=0) {
  front_offset=7;
  r=front_thick/2;
  hull() {
    intersection() {
      union() {
	translate([0, -front_offset, 5]) rounded_handle(wide, front_thick);
	translate([-wide/2+r, -front_offset-front_slope, -bottom]) cylinder(r=r, h=e);
	translate([+wide/2-r, -front_offset-front_slope, -bottom]) cylinder(r=r, h=e);
      }
      translate([-50, -30, -bottom]) cube([100, 30, 30]);
    }
    //translate([-wide/2, -front_thick/2-front_offset, 0]) cube([wide, front_thick/2+front_offset, e]);
  }
}

module outer_handle(wall_thick=1.5) {
  render() minkowski() {
    handle();
    cylinder(r=wall_thick/2, h=wall_thick/2);
  }
}

module curved_handle_2d(height=25, top_r=9, curve_r=8) {
  top_circle_pos = height - top_r;
  touch_distance = top_r + curve_r;
  y_pos = top_circle_pos/2;
  y_cicle_distance = top_circle_pos - y_pos;
  x_pos = sqrt(touch_distance*touch_distance - y_cicle_distance*y_cicle_distance);

  touch_elevation = y_cicle_distance * curve_r/touch_distance;  // linear
  difference() {
    union() {
      translate([0, top_circle_pos]) circle(r=top_r);
      fumble=4;  // Maybe calculate that we have a certain bottom squareness?
      square([top_r+fumble, y_pos + touch_elevation]);
    }
    translate([x_pos, y_pos]) circle(r=curve_r);
    thumb_rest=3*curve_r;
    //translate([0, height+thumb_rest-top_r]) circle(r=thumb_rest);

    translate([-100, -50]) square([100, 100]);  // only keep one half
  }
}

module curved_handle(height=27.7+1, top_r=9, curve_r=10) {
  rotate_extrude() curved_handle_2d(height, top_r, curve_r);
}

if (false) difference() {
  rounded_handle();
  draw_fingers();
}

hex_radius=12;

module hex_handle() {
  render() rotate([0, 0, 30]) intersection() {
    curved_handle();
    cylinder(r=hex_radius, h=30, $fn=6);
  }
}

module hex_grid(grid_x = 1, grid_y = 1) {
  slack=0.05;
  dist = hex_radius * (sqrt(3) + slack);
  for (x=[0:1:grid_x-1+e]) {
    for (y=[0:1:grid_y-1+e]) {
      offset = y % 2 == 0 ? 0 : 0.5;
      x_pos = (x + offset) * dist;
      y_pos = y * (hex_radius * (1.5 + slack));
      translate([x_pos, y_pos, 0]) hex_handle();
    }
  }
}

//curved_handle(height = 25, top_r = 9, curve_r = 8);
//hex_handle();

module print_handle() {
  difference() {
    outer_handle();
    handle(bottom=4);
  }

  // grab bar
  intersection() {
    translate([0, -finger_dia/2 - 7 - front_slope, 0]) rotate([0, 90, 0]) translate([0, 0, -35]) cylinder(r=4, h=70);
    outer_handle();
  }
}

module nostrils(extra=0, side=0) {
  ndist=finger_dia/2+1;
  translate([0, 0, finger_dia/2 + 1]) {
    if (side <= 0) hull() {
      translate([-ndist, 0, 0]) sphere(r = finger_dia/2 + extra);
      translate([-ndist, -20, 0]) sphere(r = finger_dia/2+extra);
    }
    if (side >= 0) hull() {
      translate([+ndist, 0, 0]) sphere(r = finger_dia/2+extra);
      translate([+ndist, -20, 0]) sphere(r = finger_dia/2+extra);
    }
  }
}

module nose_body() {
  ndist=finger_dia/2;
  outer_r=finger_dia;

  intersection() {
    union() {
      hull() {
	linear_extrude(e) {
	  translate([-ndist, 0, 0]) circle(r=finger_dia/2);
	  translate([+ndist, 0, 0]) circle(r=finger_dia/2);
	  translate([0, finger_dia, 0]) circle(r=finger_dia/2);
	}
	translate([0, finger_dia, 0]) sphere(r=finger_dia/2);
	nostrils(extra=-2);
      }

      hull() {
	translate([+ndist/4, 15, 0]) sphere(r=finger_dia/2);
	nostrils(extra=1, side=-1);
      }
      hull() {
	translate([-ndist/4, 15, 0]) sphere(r=finger_dia/2);
	nostrils(extra=1, side=1);
      }

      hull() {
	translate([0, 0, 15]) sphere(r=10);
	translate([0, 10, 0]) sphere(r=finger_dia/2);
      }
    }

    // Keep size
    translate([-50, -5, 0]) cube([100, 100, 50]);
  }
}

module nose_assembly() {
  difference() {
    nose_body();
    nostrils();
  }
}

module nose_stl() {
  scale(0.6) translate([-45, 0, 67]) rotate([0, 90, 0]) import("Nose.STL");
}


//nose_assembly();
//nose_stl();

module handle_pair(offset=2) {
  translate([0, -offset, 0]) print_handle();
  rotate([0, 0, 180]) translate([0, -offset, 0]) print_handle();
}


module handle_grid(grid_x=5, grid_y=4) {

  dist_x=43;
  dist_y=52;
  for (x=[0:1:grid_x-1+e]) {
    for (y=[0:1:grid_y-1+e]) {
      x_pos = x * dist_x;
      y_pos = y * dist_y;
      translate([x_pos, y_pos, 0]) handle_pair();
    }
  }
}
//handle_grid();

module handle_hollow(height=5, extra=2) {
  minkowski() {
    linear_extrude(height=height) projection(cut=false) {
      rotate([-90, 0, 0]) handle();
    }
    cylinder(r=extra/2, h=e);
  }
}


module place_frame() {
  // provide a place frame, but don't touch the surface where there
  // might be glue leaking.
  back=15;
  front=3;
  place_thick=1;
  dy=50;
  dxx = [103/2, 242/2];

  translate([0, 0, -back]) {
    cube([160, 0.7, back+front]);
    cube([0.7, 80, back+front]);
  }

  difference() {
    union() {
      translate([0, dy+10, 0]) cube([90 + 60, 2, front]);
      rotate([0, 0, 25]) cube([150, 2, front]);
      translate([160, 0, 0]) rotate([0, 0, -180-25])  cube([176, 2, front]);
      for (dx = dxx) {
	translate([dx, 0, 0]) cube([2, dy + 30, front]);
	translate([dx, dy, front - place_thick]) {
	  handle_hollow(height=place_thick, extra=9);
	}
      }
    }

    for (dx = dxx) {
      translate([dx, dy, -e]) handle_hollow(extra=3);
      translate([dx, dy, -e]) handle_hollow(height=front-place_thick, extra=6);
    }
  }
}

//handle_hollow();
//place_frame();
//translate([103/2, 50, 0]) rotate([-90, 0, 0]) handle();
handle_grid();
