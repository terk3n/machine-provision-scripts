bash -c '
echo "=== SYSTEM ===";
uname -a;
echo "Session: $XDG_SESSION_TYPE / $XDG_CURRENT_DESKTOP";
echo;

echo "=== GPU / DRIVER ===";
lspci -nnk | sed -n "/VGA compatible controller/,+3p";
modinfo amdgpu | grep -E "version|vermagic";
echo;

echo "=== DRM CONNECTORS & MODES ===";
for c in /sys/class/drm/card*-*/status; do
  echo "$(basename "$(dirname "$c")"): $(cat "$c")";
  [ -f "$(dirname "$c")/modes" ] && echo "  modes: $(tr "\n" "," < "$(dirname "$c")/modes")";
  [ -f "$(dirname "$c")/dpms" ] && echo "  dpms: $(cat "$(dirname "$c")/dpms")";
done;
echo;

echo "=== EDID (hash + size) ===";
for e in /sys/class/drm/card*-*/edid; do
  [ -r "$e" ] && echo "$(basename "$(dirname "$e")"): $(wc -c < "$e") bytes, sha256=$(sha256sum "$e" | cut -d" " -f1)";
done;
echo;

echo "=== GPU POWER ===";
for p in /sys/class/drm/card0/device/power_dpm_*; do
  [ -f "$p" ] && echo "$(basename "$p"): $(cat "$p")";
done;
echo "runtime_status: $(cat /sys/class/drm/card0/device/power/runtime_status 2>/dev/null)";
echo;

echo "=== ASPM ===";
lspci -vv | awk "/VGA compatible controller/{f=1} f&&/ASPM|LnkCap|LnkSta/{print}";
echo;

echo "=== RECENT DRM/AMDGPU ERRORS (last boot) ===";
journalctl -b -k | grep -iE "amdgpu|drm|dp|link|edid|aspm|training|reset" | tail -n 100
'
