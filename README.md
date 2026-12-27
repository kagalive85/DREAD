# DREAD

*Something followed you back.*

A short, single-player horror shooter. A resurrected soldier. Eleven missing minutes. A bell that won't stop ringing.

## Play on Windows 11

Extract the entire DREAD-Windows-x64.zip to a local folder. Open DREAD.exe. Keep DREAD.pck beside it. No editor, compiler, online services or installation required. The build is unsigned. The repository holds the project source and assets. The compiled ZIP is delivered separately.

Choose **New Descent** and **Penitent** for the intended difficulty. **Pilgrim** reduces incoming damage. Complete a descent to unlock **Nightmare**. Checkpoints are automatic on entering a location and after transactions in the Ossuary. Continue resumes from the checkpoint. New Descent replaces it. The last checkpoint remains available after the ending.

This game contains rapid lighting changes, gunfire, disturbing sounds, gore and dismemberment. The cinematic slider reduces screen effects and camera shake. Strobes and combat flashes can still occur at zero.

## Field manual

| Input | Action |
| --- | --- |
| WASD, Shift | Move and sprint |
| Left mouse, right mouse | Fire and focus aim |
| G or middle mouse | Special round |
| R, 1–4, mouse wheel | Reload and select unlocked weapons |
| E, L | Interact and toggle flashlight |
| V | Cross the Veil and return |
| Space | Riftstep in your movement direction, or skip a story sequence |
| Q | Reflex slows the world for a few seconds |
| F | Reave a wounded lesser demon within nine metres for vitality |
| C | Possess a lesser demon for ten seconds |
| X | Judgement strikes nearby enemies in sight |
| Tab, Esc | Read recovered records and pause |
| W/S, Enter, Esc | Navigate menus, select and go back |
| Left/right | Adjust a setting or change journal pages |

Follow the red diamond to the seal. Press E nearby. Use V to pass the blue gate, then V again on the other side. Violet records appear only in the Veil. Lingering attracts stalkers and raises corruption. The chapel offers research and crafting. Spend marrow from defeated enemies, seals, caches and witnesses. Abilities draw from the same regenerating essence reserve. At low ammunition, Vigil can always reload.

| Weapon | Special round | Cost |
| --- | --- | --- |
| Vigil | Hammer fires one concentrated shot | 3 rounds |
| Vesper | Slug trades spread for long-range damage | 2 shells |
| Arc | Chain leaps between visible targets | 8 charges |
| The Maw | Siphon returns health on hit and adds corruption | 2 rounds |

## Display and audio

The intended setup is 1920 × 1080, keyboard and mouse, stereo headphones or speakers, and a Vulkan-capable GPU. The initial profile uses full render resolution, volumetric fog, screen-space ambient occlusion, glow and cinematic post-processing. Enable the frame counter in Settings. For more headroom, try an 80% render scale or turn down volumetric fog and SSAO. If the desktop is smaller than 1080p use fullscreen. The 30–45 fps target has not been benchmarked on an RTX 3060 Ti.

Save file on Windows — `%APPDATA%\Godot\app_userdata\DREAD\eleven.cfg`.

## Source

```sh
git clone https://github.com/kagalive85/DREAD.git
cd DREAD
```

Open project.godot with Godot 4.7.2 Standard. Meshes and sound cues are checked in. The optional Python tools regenerate sculpted meshes (NumPy, scikit-image, trimesh) and sound effects (NumPy, SciPy). See PLAN.md and CREDITS.md.

For a command-line rebuild, install the matching official Godot Windows x86_64 release export template and run these commands in the repository.

```sh
godot --headless --import
godot --headless -- --tour
godot --headless --export-release "Windows Desktop" DREAD.exe
```

The editor-only tour loads each stop, checks reachable locations, exercises a shot, transitions through both boss forms and selects an ending. It skips normal save writes. Include CREDITS.md and the licenses folder with a build. The export uses the official Godot runtime and compiled GDScript bytecode in a separate pack.
