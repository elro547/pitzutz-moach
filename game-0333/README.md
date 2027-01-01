# 03:33

First playable chapter of a realistic mystery for Windows, made with Godot 4.7.

- `tools/fetch_assets.py` downloads the scans and textures (not kept in git). Run it first, then `godot --headless --path . --import`.
- `scripts/world.gd` builds the level, `game.gd` runs the story, `player.gd` and `hands.gd` are the player.
- `godot --headless --fixed-fps 60 --path . -- --auto` plays the whole chapter and checks it.
- `tools/shot.sh living,street` renders pictures into `shots/`.
- `tools/make_audio.py`, `tools/make_marks.py` and `tools/make_decals.py` generate the sounds, hidden traces, handwriting, signs and wall damage.
- `scripts/detail.gd` holds the physics toys, clutter and street life; `actor.gd` moves characters with recorded motion.

## Credits
Models, textures and skies: Poly Haven (CC0). Characters: Microsoft Rocketbox (MIT). Fonts: Heebo, Rubik, Rubik Dirt, Secular One and Gveret Levin (OFL).
Voices: temporary, generated with Chatterbox (MIT) from its public demo reference voices; to be replaced before any release.
