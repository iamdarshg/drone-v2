/*
 * Pancam Mast Assembly (PMA) for MER (Spirit/Opportunity)
 * Designed for OpenSCAD
 *
 * Features:
 * - 35mm OD PVC Mast support
 * - SG-90 Servo integration for Deployment, Azimuth, and Elevation
 * - ESP32-CAM housing in Pancam
 * - Bolt-together assembly (M3, M4, M6)
 * - Wiring channels
 */

// --- GLOBAL PARAMETERS ---
$fn = 64;
epsilon = 0.01;

// Mast Parameters
MAST_OD = 35;
MAST_ID = 31; // Assume ~2mm wall thickness, adjustable
CONNECTOR_LENGTH = 30;

// Fastener Parameters (including clearances)
M3_D = 3.4;
M4_D = 4.4;
M6_D = 6.4;
M3_NUT_D = 6.2;
M3_NUT_H = 2.5;

// SG-90 Servo Dimensions
SERVO_BODY_W = 12.5;
SERVO_BODY_L = 23.0;
SERVO_BODY_H = 22.5;
SERVO_FLANGE_L = 32.5;
SERVO_FLANGE_H = 2.5;
SERVO_FLANGE_OFFSET = 18.0; // height from bottom to bottom of flange
SERVO_SHAFT_D = 5.0;
SERVO_SHAFT_OFFSET = 6.0; // offset from one end of body

// ESP32-CAM Dimensions
ESP32_W = 27.5;
ESP32_L = 40.5;
ESP32_H = 5.0; // PCB + components
ESP32_LENS_D = 8.5;
ESP32_LENS_OFFSET_X = 0; // centered in W
ESP32_LENS_OFFSET_Y = 10; // from "top" edge

// PMA Proportions (scaled based on 60mm flange)
UPPER_FLANGE_D = 60;
AZIMUTH_HOUSING_D = 55;
CAMERA_BAR_W = 160;
CAMERA_BAR_H = 40;
PANCAM_D = 45;
PANCAM_L = 50;

// --- HELPER MODULES ---

module servo_mockup() {
    color("blue") {
        // Main Body
        translate([-SERVO_BODY_L/2, -SERVO_BODY_W/2, 0])
            cube([SERVO_BODY_L, SERVO_BODY_W, SERVO_BODY_H]);
        // Flanges
        translate([-SERVO_FLANGE_L/2, -SERVO_BODY_W/2, SERVO_FLANGE_OFFSET])
            cube([SERVO_FLANGE_L, SERVO_BODY_W, SERVO_FLANGE_H]);
        // Shaft
        translate([SERVO_BODY_L/2 - SERVO_SHAFT_OFFSET, 0, SERVO_BODY_H])
            cylinder(d=SERVO_SHAFT_D, h=4);
    }
}

module esp32_cam_mockup() {
    color("red") {
        difference() {
            translate([-ESP32_W/2, -ESP32_L/2, 0])
                cube([ESP32_W, ESP32_L, ESP32_H]);
            // Lens hole for reference
            translate([0, ESP32_L/2 - ESP32_LENS_OFFSET_Y, -1])
                cylinder(d=ESP32_LENS_D, h=ESP32_H+2);
        }
        // Flash LED
        translate([8, ESP32_L/2 - 10, ESP32_H])
            cube([4,4,2], center=true);
    }
}

module bolt_hole(d, h, nut=false) {
    cylinder(d=d, h=h, center=true);
    if (nut) {
        translate([0,0,h/2 - M3_NUT_H/2])
            cylinder(d=M3_NUT_D, h=M3_NUT_H+epsilon, $fn=6);
    }
}

// --- MODULES ---

module base_deployment_drive() {
    difference() {
        union() {
            // Main Base Plate
            translate([0,0,0])
                cylinder(d=80, h=5);

            // The "Skewed" Hinge Block
            // In the real MER, the deployment axis is angled 45 degrees
            translate([0,0,5])
            intersection() {
                cylinder(d=60, h=40);
                translate([-30, -30, 0]) cube([60,60,40]);
            }

            // Support for the hinge
            translate([0,0,5])
                rotate([0, 45, 0])
                translate([0,0,-10])
                cylinder(d=40, h=60);
        }

        // Cutout for the servo
        translate([15, 0, 20])
            rotate([0, -45, 0])
            translate([0, 0, -SERVO_BODY_H/2])
            servo_cutout();

        // Mounting holes for the base
        for(a=[0:120:359]) rotate([0,0,a]) translate([32, 0, -1]) cylinder(d=M4_D, h=10);

        // Clearance for the moving part
        translate([0,0,30])
            rotate([0, 45, 0])
            translate([0,0,0])
            cylinder(d=MAST_OD + 5, h=100);
    }
}

module servo_cutout() {
    // Body
    translate([-SERVO_BODY_L/2, -SERVO_BODY_W/2, 0])
        cube([SERVO_BODY_L, SERVO_BODY_W, SERVO_BODY_H + 10]);
    // Flanges
    translate([-SERVO_FLANGE_L/2, -SERVO_BODY_W/2, SERVO_FLANGE_OFFSET])
        cube([SERVO_FLANGE_L, SERVO_BODY_W, SERVO_FLANGE_H + 1]);
    // Shaft Clearance
    translate([SERVO_BODY_L/2 - SERVO_SHAFT_OFFSET, 0, SERVO_BODY_H])
        cylinder(d=SERVO_SHAFT_D + 2, h=20);
}

module mast_connector() {
    difference() {
        union() {
            // Hinge part
            rotate([0, 45, 0])
            cylinder(d=40, h=20, center=true);

            // Tube socket
            rotate([0, 45, 0])
            translate([0,0,10])
            cylinder(d=MAST_OD + 6, h=CONNECTOR_LENGTH);
        }

        // PVC Tube hole
        rotate([0, 45, 0])
        translate([0,0,12])
        cylinder(d=MAST_OD, h=CONNECTOR_LENGTH + epsilon);

        // Wiring hole
        rotate([0, 45, 0])
        cylinder(d=10, h=100, center=true);

        // Servo horn attachment
        rotate([0, 45, 0])
        translate([0,0,-11])
        cylinder(d=12, h=5);
    }
}

module azimuth_drive() {
    difference() {
        union() {
            // Mast top cap
            cylinder(d=MAST_OD + 6, h=CONNECTOR_LENGTH);

            // Pan housing base
            translate([0,0,CONNECTOR_LENGTH])
                cylinder(d=UPPER_FLANGE_D, h=10);

            // Servo holder structure
            translate([0,0,CONNECTOR_LENGTH + 10])
                cylinder(d=UPPER_FLANGE_D, h=30);
        }

        // PVC Tube hole
        translate([0,0,-1])
            cylinder(d=MAST_OD, h=CONNECTOR_LENGTH + 1);

        // Wiring channel through center
        translate([0,0,-10])
            cylinder(d=12, h=100);

        // Servo cutout for pan
        translate([0, 0, CONNECTOR_LENGTH + 15])
            rotate([180, 0, 0])
            servo_cutout();

        // Bearing/Pivot seat
        translate([0,0,CONNECTOR_LENGTH + 35])
            cylinder(d=30, h=10);
    }
}

module pan_head() {
    difference() {
        union() {
            // Rotating plate
            cylinder(d=UPPER_FLANGE_D, h=5);

            // Supports for elevation axis
            translate([-25, -20, 5])
                cube([10, 40, 40]);
            translate([15, -20, 5])
                cube([10, 40, 40]);
        }

        // Center hole for wires
        translate([0,0,-10])
            cylinder(d=10, h=50);

        // Elevation axis holes
        translate([-40, 0, 30])
            rotate([0, 90, 0])
            cylinder(d=M4_D, h=80);

        // Servo cutout for elevation (on one of the supports)
        translate([20, 0, 30])
            rotate([0, 90, 0])
            translate([0,0,-SERVO_BODY_H/2])
            servo_cutout();
    }
}

// Preview
translate([0, 0, 0]) base_deployment_drive();
color("green") translate([0,0,30]) rotate([0, -45, 0]) translate([0,0,-30])  mast_connector();

module camera_bar() {
    difference() {
        union() {
            // Main horizontal bar
            translate([-CAMERA_BAR_W/2, -15, -10])
                cube([CAMERA_BAR_W, 30, 20]);

            // Mini-TES housing (center-ish)
            translate([-25, -25, -10])
                cube([50, 50, 60]);

            // Mounting ears for elevation axis
            translate([-14, -20, -10])
                cube([28, 40, 10]);
        }

        // Hollow out Mini-TES
        translate([-22, -22, -7])
            cube([44, 44, 55]);

        // Elevation axis hole
        rotate([0, 90, 0])
            cylinder(d=M4_D, h=40, center=true);

        // Wiring channel inside bar
        translate([-CAMERA_BAR_W/2 - 1, -5, -5])
            cube([CAMERA_BAR_W + 2, 10, 10]);

        // Slot for servo horn
        translate([15, 0, 0])
            rotate([0, 90, 0])
            cylinder(d=15, h=5, center=true);
    }
}

module navcams() {
    // Navcams are the smaller cameras on the bar
    for(side = [-1, 1]) {
        translate([side * 35, 15, 0])
        rotate([-90, 0, 0])
        difference() {
            cylinder(d=20, h=15);
            translate([0,0,5]) cylinder(d=16, h=11);
        }
    }
}

module pma_details() {
    // Sun sensors on top of camera bar
    for(side = [-1, 1]) {
        translate([side * 70, 0, 10])
            cylinder(d=10, h=5);
    }

    // Cable wrap simulation on the mast top
    for(i = [0:5]) {
        translate([0, 0, i*2])
            difference() {
                cylinder(d=MAST_OD + 8, h=1);
                cylinder(d=MAST_OD + 5, h=1.1);
            }
    }
}

module pma_full_assembly(deploy_angle=0, pan_angle=0, tilt_angle=0) {
    // Base and Deployment
    base_deployment_drive();

    rotate([0, 45, 0]) // Skewed axis
    rotate([45 + deploy_angle, 0, 0])
    translate([0,0,0]) {
        mast_connector();

        // Mast tube (simulated)
        translate([0,0,10])
            %cylinder(d=MAST_OD, h=200);

        // Azimuth assembly
        translate([0,0,210]) {
            azimuth_drive();

            rotate([0, 0, pan_angle]) {
                pan_head();

                // Camera bar and elevation
                translate([0, 0, 30])
                rotate([tilt_angle, 0, 0]) {
                    camera_bar();
                    navcams();
                    pma_details();

                    translate([-CAMERA_BAR_W/2 + 15, 0, 10])
                        pancam_housing(is_real=true);
                    translate([CAMERA_BAR_W/2 - 15, 0, 10])
                        pancam_housing(is_real=false);
                }
            }
        }
    }
}

module pancam_housing(is_real=true) {
    difference() {
        union() {
            // Main cylindrical housing
            rotate([-90, 0, 0])
                cylinder(d=PANCAM_D, h=PANCAM_L);

            // Mounting bracket
            translate([-15, 0, -PANCAM_D/2])
                cube([30, 15, 10]);
        }

        if (is_real) {
            // Hollow out for ESP32-CAM
            translate([-ESP32_W/2 - 1, 5, -ESP32_L/2 - 1])
                cube([ESP32_W + 2, PANCAM_L, ESP32_L + 2]);

            // Aperture for lens
            translate([0, PANCAM_L + epsilon, ESP32_L/2 - ESP32_LENS_OFFSET_Y])
                rotate([90, 0, 0])
                cylinder(d=12, h=10);

            // Slot for SD card / wires
            translate([-10, -1, -25])
                cube([20, 10, 50]);
        } else {
            // Fake lens aperture
            translate([0, PANCAM_L + epsilon, 0])
                rotate([90, 0, 0])
                cylinder(d=12, h=10);
        }
    }
}

// --- FINAL ASSEMBLY & PREVIEW ---

// Animation/Pose parameters
deploy = 90; // 0 to 90
pan = 20;    // -180 to 180
tilt = -15;  // -90 to 90

pma_full_assembly(deploy, pan, tilt);

// Individual parts for export (uncomment as needed)
/*
base_deployment_drive();
mast_connector();
azimuth_drive();
pan_head();
camera_bar();
navcams();
pancam_housing(is_real=true);
pancam_housing(is_real=false);
*/
