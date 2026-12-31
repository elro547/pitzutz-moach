#!/bin/sh
# tools/shot.sh name1,name2 : renders pictures of the level without a screen
cd "$(dirname "$0")/.." && mkdir -p shots
VK_ICD_FILENAMES=$(ls /usr/share/vulkan/icd.d/lvp*.json) xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --rendering-method forward_plus --resolution ${RES:-960x540} --windowed --audio-driver Dummy res://${SC:-shots}.tscn -- shots "$1" 2>&1 | grep -vE "^$|sandbox"
