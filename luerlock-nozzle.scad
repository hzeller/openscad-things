/*
Female luer lock piece, for dimensions see
Also fits syringes without lock threads
https://www.sedgeochem.uni-bremen.de/luer%20connector.html
*/

$fn=60;
e=0.01;
innertol=0.35; //printer dependent adjustment for snug fit to syringe

module luerthreads() {
    // thread profile
    pts=[[0,-0.5],[2.8,-0.5],[2.8,0],[2.0,0.5],[0.8,0.5],[0,0]];
    difference(){
        union(){ // cylinder with threads
            cylinder(h=9.0,d=6.7, center=true, $fn=100);
            translate([0,0,-(4.5-2.5)])
                linear_extrude(5,twist=-360,center=true,$fn=100)
            union(){// first and second threads, double helix
                translate([-1.4,6.7/2-0.1,0])polygon(pts);
                rotate([180,0,0])translate([-1.4,6.7/2-0.1,0])polygon(pts);
            }
        }
        // inner luer cone
        cylinder(h=10,d1=4.3+innertol,d2=3.76+innertol,center=true, $fn=100);
    }
}

module front(r=5/2, height=20) {
  s_r=r+1;
  difference() {
    union() {
      cylinder(r1=6.7/2, r2=r, h=height);
      translate([0, 0, height]) sphere(r=s_r);
    }
    translate([0, 0, -e]) cylinder(d=3.76, h=height+s_r);
  }
}

translate([0, 0, -4.5]) luerthreads();
front();
