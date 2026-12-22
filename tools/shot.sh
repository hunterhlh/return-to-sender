cd "$(dirname "$0")/.."; G=${GODOT:-godot}; $G --headless --path . --import 2>&1 | grep -E "ERROR|Parse" | head -5
rm -rf /tmp/shots; timeout 260 xvfb-run -a -s "-screen 0 1560x960x24" $G --path . --resolution ${R:-1480x720} --audio-driver Dummy -s tools/shots.gd 2>&1 | grep -vE "^$|Godot|OpenGL|V-Sync|vsync|^shot" | head -${N:-30}; ls /tmp/shots | wc -l
