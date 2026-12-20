led=platform::micmute
last=

sync_led() {
  local state=0 volume
  volume=$(wpctl get-volume @DEFAULT_AUDIO_SOURCE@ 2>/dev/null || true)
  [[ $volume == *MUTED* ]] && state=1
  [[ $state == "$last" ]] && return
  brightnessctl -q -d "$led" set "$state"
  last=$state
}

sync_led
pactl subscribe | while read -r line; do
  case $line in
    *" on source "* | *" on server "*) sync_led ;;
  esac
done
