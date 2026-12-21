# GTA SPPU 2.0

Map-first, mobile-oriented Godot project.

## Version 1.0: campus ground and roads
- Campus grass surface
- First-pass outer campus boundary
- First-pass internal road network
- White map footprints represented as empty reserved plots
- No buildings or gameplay objects yet

## Scale and orientation
- Target: 1 Godot unit = 1 metre.
- North is up on the supplied Pune University Plan.
- Calibration uses the printed 0–400 m scale bar, measured at approximately 255 image pixels: 400 / 255 = 1.5686 m per source-image pixel.
- All features use one shared source-image coordinate system. No campus section is independently stretched.
- The supplied plan is schematic, not a survey drawing. This geometry is a first-pass visual trace and must be checked against current satellite imagery or authoritative campus GIS before it is treated as geographically exact.

## Open in Godot
Open this repository folder in Godot 4.7.x and run `scenes/main.tscn`.

The current scene includes a third-person low-poly player, mobile movement/look controls, and a prototype flight toggle. Runtime testing on the target Android device is still required.

## Next mapping work
1. Calibrate the traced boundary against authoritative campus GIS or georeferenced imagery.
2. Refine road centre-lines, widths, and junctions against the printed plan.
3. Finish tracing every reserved white footprint while keeping all coordinates in the same metre scale.
4. Compare measured campus dimensions and area against a reliable survey reference.
5. Only then begin building models.

## Version 1.2: first walkable prototype

- Walkable campus ground with collision generated from the campus outline.
- Low-poly third-person player character.
- Touch joystick on the lower-left side of the screen.
- Drag on the right side to rotate the camera.
- On-screen Sprint and Jump buttons.
- Keyboard fallback: WASD / arrow keys, Shift to sprint, Space to jump.
- Character movement is camera-relative.

Controls are a first functional prototype, not yet the final PUBG/BGMI-style HUD editor. Custom button dragging, resizing, opacity, saved layouts, vehicles, and a minimap remain future work.

## Test notes

This project has been updated in GitHub, but it has not been run in a Godot runtime by the assistant. Test on the target Android device. If the player spawns outside the ground, falls through it, or a script error appears, send the full debugger message and screenshot.

## Version 1.3: flight and campus surface pass

- Added a FLY toggle for free-flight exploration.
- Added hold-to-rise and hold-to-descend buttons.
- Added BOOST for faster ground movement and faster flight.
- Jump while flying exits flight mode and begins a controlled descent.
- Keyboard flight altitude: E to rise, Q to descend; Shift boosts.
- Added rounded road junction caps to reduce gaps at bends and intersections.
- Added low perimeter collision barriers to help keep the player within the campus boundary.

The campus geometry remains a hand-traced approximation of the supplied plan. Road alignment, plot positions, and boundary accuracy still need further map-reference refinement. This build has not been executed in Godot by the assistant; test it on the target device.

## Version 1.4: reference-scale mapping pass

- Expanded the reserved white building/structure footprints from 10 coarse placeholders to 30 individually traced flat plots, keeping them empty for later building work. One footprint entirely outside the traced boundary was removed pending accurate remapping; 28 placeholders remain after reserving the Main Building footprint.
- Preserved one shared coordinate system for boundary, roads, and plots.
- Retained the source-plan scale-bar calibration: 400 metres / approximately 255 pixels = 1.5686 metres per source pixel.
- At this calibration, the current traced campus outline spans approximately 1.68 km east-west and 1.80 km north-south. Its polygon area is approximately 1.74 km² (about 430 acres). These are derived from the current hand-traced outline, not survey measurements.
- The scale bar is the controlling reference. Do not independently stretch individual zones or buildings to make them fit.
- The outline-derived area differs from the commonly quoted campus acreage, so boundary tracing and scan distortion still need validation against an authoritative GIS/survey layer before claiming exact real-world accuracy.

This is a geometry/reference pass, not a decorative pass. Roads and plot positions remain schematic traces from the supplied raster plan; a scanned campus diagram cannot establish survey-grade coordinates by itself.

## Version 1.5: map measurement audit

- Added a startup audit that measures the traced boundary's width, height, and polygon area from the current shared source-pixel calibration.
- The audit prints the measured values in the Godot Output panel.
- It warns when the traced area differs from the university's published approximate 411-acre campus area by more than 2%.
- The audit intentionally does not stretch or shrink the map to force a match. The printed scale bar and the campus boundary are separate pieces of evidence; if they disagree, the boundary trace or scan distortion must be checked first.
- Current outline at 400 m / 255 px: approximately 1,678 m east-west, 1,798 m north-south, and 429.9 acres. The 411-acre figure is published by SPPU, so this draft boundary needs a more careful trace before building placement is locked.
- The official campus directory map enumerates 77 marked places. These names can become a future POI checklist, but no building or POI coordinates should be invented from the directory list alone.

### Map accuracy gate before building work

Do not start building models until:
1. The perimeter has been traced against a georeferenced source or confirmed campus survey.
2. Major road junctions are checked against the official campus map and satellite imagery.
3. The 411-acre published area discrepancy is understood rather than hidden by arbitrary scaling.
4. Key reference points (Main Gate, Main Building, Jayakar Library, Sports Complex, IUCAA and hostel clusters) are placed from measured map coordinates.

## Version 1.7: mobile controls and geometry corrections

- Moved the shared southern road endpoint inward so the connected road paths remain within the current traced boundary.
- Removed one reserved footprint that was entirely outside the traced boundary rather than inventing a new real-world location for it.
- Moved the camera-look touch zone above the BOOST button to prevent overlapping touch handling.
- Synchronized the FLY button label and pressed state when flight is exited using JUMP.
- Reset vertical flight controls whenever flight mode is disabled.

## Version 1.6: second-pass code review and defensive fixes

- Corrected the mobile joystick node reference so player movement reads the actual HUD control.
- Added a runtime type check when instantiating the mobile HUD script; a wrong script base type now reports a clear error instead of being assigned blindly.
- Added a missing-player-controller guard before spawning the player.
- Kept the third-person camera pitch in the camera offset calculation.
- Kept the mobile look-touch region above the action-button area.
- Set the handheld display orientation to landscape.
- Re-fetched the changed scripts from GitHub after committing to verify the saved contents.

This is a source review and defensive-fix pass, not a claim of runtime certification. Godot 4.7.2 editor/import/play testing on Android is still required. Known limitations remain: the campus map is a hand-traced schematic, buildings and named POIs are not yet modelled, and the HUD does not yet support drag-to-reposition, resizing, opacity controls, or saved layouts.


## Version 1.8: Main Building placement correction

- Main Building is landmark **9 (Main Building & VC's Office)** on the user-provided Pune University Campus plan.
- Moved the building from the earlier incorrect eastern placement to the central location shown on the plan, just south-west of the central road junction.
- Approximate centre in the current traced source coordinate system: (605, 545). This is an image-trace placement, not a surveyed coordinate.
- The model's 91.4 m long axis remains north-south; its entrance faces east toward the internal approach road.
- Removed the overlapping central reserved-plot placeholder so the building is not drawn over a white empty plot.
- The plan scan and current campus trace are schematic and have not been georeferenced. Confirm alignment and setbacks in the Android build before treating this as a final survey-accurate location.
- Static coordinate/source review only. Godot 4.7.2 import, parser, collision and Android runtime checks remain pending.


## Version 1.8.1 integration: detailed Main Building

- `scenes/buildings/main_building.tscn` is now the detailed v1.8.1 model (replaces the simplified blockout). Same path and filename, so `campus_world.gd` loads it unchanged.
- Added `scenes/buildings/test_main_building.tscn`, a standalone viewer (building, ground, sun, camera). Its resource path points to `res://scenes/buildings/main_building.tscn`. It is not the startup scene; open it manually in the editor and press Play Current Scene (F6) to inspect the model.
- The model is self-contained: no external textures, scripts or meshes; all materials/meshes/collision shapes are sub-resources.
- Placement is unchanged: centre (605, 545) in source coordinates, Y rotation 90 degrees, long axis north-south, entrance (+Z local) facing east. The building's local +Z entrance matches the old blockout.
- No gameplay scripts, project settings, roads or plots were changed.
- Static review only. Godot 4.7.2 import/parser, collision and Android runtime testing have NOT been performed.

## Version 1.8.2: walkable Main Building interior

- The Main Building is now hollow and enterable. Exterior faces/dimensions are unchanged; the old solid wall boxes and their solid collision were replaced by real walls (0.6 m thick), floors, ceilings and wall-segment collision.
- **Main entrance:** a double door at the east-facing front (top of the porch steps) opens automatically when the player walks up and closes when they leave. No button needed.
- **Interior:** central Main Hall (reception desk, benches, columns, lamps), a VC's Office room at the back (own door, desk, chair), and doorways with double doors into the hollow Left and Right Wings. The tower base occupies the front-right corner of the hall.
- Warm omni lights (6) and emissive ceiling lamps; Label3D signs for Main Hall, VC's Office, Left Wing and Right Wing.
- New script `scripts/door.gd` (auto-open door; uses the `player` group already set by the player controller).
- Upper floors / stairs, room subdivisions inside the wings and interior textures are not modelled yet.
- Static validation only (resource IDs, parents, node names, load_steps). Not run in Godot 4.7.2; collision, door behaviour and lighting spill need an on-device check.


## Version 1.9: ground and road graphics pass (in progress)

Scope:
- Basic grass surface texture with restrained colour variation. No dense grass meshes or expensive terrain detail.
- Textured asphalt road surfaces using the existing traced road centre-lines and shared metre scale.
- Paved sidewalks on both sides of each road path, with raised kerbs.
- Dashed centre markings on selected primary road paths only; local roads remain unmarked where a centre line would be inappropriate.
- Existing campus boundary, road centre-line coordinates, Main Building placement, gameplay and lighting setup are not intentionally changed.
- No new lighting or atmosphere effects are part of this graphics pass.
- Android performance and visual inspection are pending after import on the target phone. Road junction seams, sidewalk continuity and marking placement must be checked in the running build before this version is called complete.


### v1.9 source audit fixes

- Rebuilt road, sidewalk and kerb strips with shared mitered offsets at polyline bends to reduce open corner seams.
- Replaced the flat kerb ribbon with a raised kerb mesh that includes top and vertical side faces.
- Corrected triangle winding based on the intended face normal so strips render consistently on both sides of a road.
- Added guards for short paths and empty generated meshes.
- Kept the existing road centre-line coordinates and metre calibration unchanged.

Static source review and GitHub re-fetch completed. A Godot 4.7.2 parser/import run and Android visual/performance test are still required; this source audit does not claim runtime validation.


## Version 2.0: Main Building visual refinement

- Refined the Main Building's exterior palette toward warm Pune-era sandstone, pale architectural trim, darker roof tiles and deeper window recesses.
- Refined the plinth, floor and interior plaster palette for clearer material separation.
- Kept the existing building geometry, footprint, entrance orientation, collision, interior rooms, furniture, doors and labels unchanged.
- Reduced the intensity and range of the six existing interior OmniLights and softened emissive lamp brightness. No exterior lighting rig, dynamic shadows, volumetric effects or atmosphere system was added.
- This is a restrained material and lighting pass intended to improve readability without a large mobile rendering cost.
- Godot 4.7.2 import/parser and Android visual/performance checks remain pending. Inspect exterior colours in daylight and interior visibility in the hall and rooms before treating v2.0 as complete.


## v2.0 source audit and defensive fixes

- Road offset generation now handles repeated or near-zero adjacent points without normalizing a zero-length interior segment.
- Kerb generation skips degenerate road segments before creating faces and normals.
- Road graphics reject a non-positive map scale with a clear error.
- Campus ground creation now checks that polygon triangulation produced a surface before attempting to create the walkable collision shape.
- Empty/invalid polygon triangulations are skipped with a warning instead of being passed into mesh surface creation.
- Re-fetched the changed scripts and checked the Main Building scene's subresource and external-resource IDs. No missing scene resource IDs were found.
- These are static source checks only. Godot 4.7.2 import/parser and Android runtime testing remain pending.


## Final recurring-error audit

- Checked for the previously encountered invalid `const PackedVector2Array` declarations: none found.
- Checked all source references for the previously missing `res://reference/sppu_plan_source.jpg`: no such dependency remains.
- Checked camera setup: the active player camera is added to the scene tree before its per-frame `look_at` call, and its pitch is clamped away from the vertical singularity.
- Checked for the invalid `Input.is_key_just_pressed()` API: none found; jump uses the configured `Input.is_action_just_pressed("jump")` action.
- Explicitly set Android handheld orientation to landscape to match the mobile HUD layout and documented project target.
- Re-fetched all changed files from GitHub. Static checks only; Godot 4.7.2 editor/import/parser and Android runtime testing have not been executed by the assistant.
