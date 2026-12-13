# Asset provenance

| Path | Source and use |
|---|---|
| assets/atlas.png | Original OpenAI ImageGen output for this project with a fictional neighbor, family photograph, carpet and wallpaper. The player-supplied reference image guided the art direction. No original pasted prompt or reference image is distributed. |
| assets/audio/*.wav | 27 original synthetic mono clips generated with [tools/sound.py](tools/sound.py). No sampled music, recorded actors or voice cloning. The guide tracks are temporary. |
| scripts/build.gd, house.gd, visitor.gd | Project-authored geometry, lights, camera set, particles and facial mesh, constructed at runtime. |
| shaders | Project-authored surface detail, TV, altered photo, frost, face and screen shaders. |
| docs/*.jpg | Captured in the Godot project, shown in the README. |
| UI fonts | Windows system font lookup with engine fallback. No redistributed system font files. |
| resources | Original Mongolian fiction and game data based on the supplied brief. |
| Engine in Windows build | [Godot 4.5.1 MIT license](https://github.com/godotengine/godot/blob/4.5.1-stable/LICENSE.txt) and [bundled notices](https://github.com/godotengine/godot/blob/4.5.1-stable/COPYRIGHT.txt). |

The optional offline audio authoring script uses NumPy and SciPy. Neither ships in the game. The editor, templates, virtual environment and caches are excluded from source control. No separate license for distribution of this project's source has been selected.
