cd "$(dirname "$0")/.."; timeout ${1:-280} ${GODOT:-godot} --headless --path . -s tools/bots.gd 2>&1 | grep -vE "^Godot|^$|splash|boot_logo|load_image" | cut -c1-600
