# Pancam Mast Assembly (PMA) for MER (Spirit/Opportunity)

This project provides a 3D-printable OpenSCAD model of the Pancam Mast Assembly, designed for hobbyist robotics and ESP32-CAM integration.

## Features
- **35mm PVC Mast:** Designed to use a standard 35mm OD PVC tube as the main structural element to save print time and increase strength.
- **Full Articulation:** Designed for SG-90 servos.
  - **Deployment:** Skewed 45-degree axis (like the real rover).
  - **Azimuth:** 360-degree pan.
  - **Elevation:** Tilt for the camera bar.
- **ESP32-CAM Support:** One Pancam housing is specifically designed to fit an ESP32-CAM module, with lens alignment and wiring channels.
- **Scale:** Upper flange is ~60mm, internal tube connector is 35mm.
- **Fasteners:** Uses M3 and M4 bolts for assembly.

## Files
- `pma.scad`: The main OpenSCAD source file.

## Assembly Instructions
1. **Print the parts:** Open `pma.scad` and uncomment the individual part modules at the bottom to export STLs.
2. **Mast:** Cut a 35mm OD PVC pipe to your desired height (real scale is approx 1.5m, but hobbyist scale is usually 200-400mm).
3. **Servos:** Install three SG-90 servos into the designated slots. Use M3 screws to secure them.
4. **Wiring:** Run wires through the internal channels in the camera bar, down through the azimuth drive, and into the PVC tube.
5. **Camera:** Slide the ESP32-CAM into the 'real' Pancam housing.

## Credits
Based on NASA/JPL MER Pancam Mast Assembly documentation (Warden 2004).
