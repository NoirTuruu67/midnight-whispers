# Night One · v0.2.0

## What ships

One playable night, a snow yard, entry, living room, bedroom, washroom, kitchen and store. Story progression is event-based. A single physical visitor, the radio host, phone call and cassette voices are active. The other six stories can be unlocked in the 101 MHz archive. They are short broadcasts, with no playable levels attached. The narrative in the game and menu is Mongolian.

| Code | Responsibility |
|---|---|
| scenes/night.tscn, scripts/game.gd | Stage transitions, inspector, dialogue, locks, radio, journal and encounter choreography |
| scripts/build.gd, props.gd, house.gd | Reused meshes, static collision, set dressing, snow, lights and changed objects |
| scripts/inspection.gd, cinema.gd | Live cameras, input, optical effects, cinematic shots and transitions |
| scripts/player.gd | First-person motion, crouch, flashlight, ray and distance-triggered footsteps |
| scripts/archive.gd | Save validation, previous checkpoint, controls, settings, outcome resolver |
| scripts/visitor.gd, shaders/expression.gdshader | Procedural body, AnimationPlayer knock, mesh face, eyes, jaw, gaze and mood |
| scripts/audio.gd, director.gd | Runtime buses, sound beds, dampening, distance, voice sample envelope and timed events |
| scripts/interface.gd | Keyboard and mouse UI, subtitles, screen effects |
| resources | Mongolian dialogue, seven stories, neighbor logic and recording cue sheets |

## Test record

Godot 4.5.1 stable, Windows x86-64. Run from a freshly imported repository. Tests use a temporary save name and leave the game slot alone.

- `godot --headless --script res://tests/suite.gd` passed 153 checks. These cover input and collision, 17 use rays, startup, journal data, power, radio, evidence, settings, missing sound, damaged saves, visitor and ending branches, director spacing, audio buses, all archive reels, blink, gaze, jaw, cursor tracking, volume controls, live cameras, furniture hinges and cinematic pause. The route tests advance dialogue directly.
- `godot --audio-driver Dummy --script res://tests/playback.gd` passed the timed arrival, contact, live jaw response, crossing and door closure checks on RTX 2070 with Forward+. The mixer runs in this test without playing the sound through speakers.
- `godot --script res://tests/views.gd -- full` captures views to ../../work relative to this project. Create that folder first. Screens reviewed at 1280 × 720 include the menu, entry, note, radio, visitor, changed photograph and settings.
- The Windows export launched with Vulkan and WASAPI. Its startup run exited normally after 100 frames. Verbose Vulkan startup logged absent third-party overlay manifests on the test PC. A full manual playthrough of the exported binary, subjective headphone mix, duration and performance target remain unverified.
- To profile, run a debug instance from the editor, use Debugger → Profiler and Visual Profiler and walk from the yard to the kitchen. Compare low, medium and high. Measure frame time with and without shadows, SSAO, grain and capture separately.

## Scope and known limits

This is a short development build. Playtime depends on reading, the archive and investigation. The target of 25–40 minutes has not been validated. The broader seven-night campaign, more visitors and final endings remain in design. No external identity, voice recording or online service is used by gameplay.

Mongolian subtitles carry the dialogue. A muted synthetic guide drives the mouth by default. The guide can be enabled for testing. The one visible character has a generated face mesh and shader warps with amplitude-driven speech. Body motion uses parented geometry, a keyed arm stroke and procedural animation. No skeletal IK, AnimationTree locomotion, glTF character files or full action library yet. The witness is a narrative character with fixed routes. The mirror uses a second camera with limited movement. The letters and calendar use 3D text. Room occlusion is an approximation. The clock shows narrative milestones. Entrance uses a short fade. The game has keyboard and mouse controls.

The game stores night01.json, its previous valid backup and options.json in Godot user data for Midnight Whispers. Rebinding works for the first-person commands. Esc, Space, Enter, arrows, the radio dial and F11 are contextual shortcuts. Start a fresh night from the menu to replay. Both Windows releases use the same save directory. Close one build before launching the other.

## Voice production

The cue sheets are [main lines](resources/lines.json) and [archive](resources/archive.json). Each entry has an ID, speaker, emotion, Mongolian script and subtitle time in seconds. Supply a 16-bit mono PCM file in assets/audio named after the exact ID with a .wav extension. Disable import compression for the amplitude reader. The game prioritizes these files over guide0–2. Ogg can play as well, with an estimated jaw envelope. Record clean, dry room tone and leave a brief tail. Avoid clipping. Keep the host almost conversational and unhurried. Dorj should sound cold and reluctant to explain his old address. Use a close, ordinary household voice for the grandmother. Never read the speaker labels aloud.

## Windows packaging

Follow README.md for command-line export. The preset embeds the project data in a single executable. Include the Godot 4.5.1 LICENSE.txt and COPYRIGHT.txt notices alongside the executable. No code-signing certificate was used.
