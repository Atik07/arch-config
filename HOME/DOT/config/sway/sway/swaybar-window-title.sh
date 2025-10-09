#!/bin/bash

while true; do

# data and time
date=$(date "+%Y/%m/%d")
time=$(date "+%H:%M")

# audio
audio_volume=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ | awk '{print int($2 * 100)}')
audio_is_muted=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ | grep -q "Mute")

if [ $audio_is_muted = "true" ]
then
    audio_active='🔇'
else
    audio_active='🔊'
fi

# network
interface=$(ip route | awk '/default/ {print $5}')
network_status=$(cat /sys/class/net/$interface/operstate 2>/dev/null || echo "down")
ip_address=$(ip -4 addr show $interface | awk '/inet / {print $2}' | cut -d/ -f1)
ssid=$(iw dev "$(ip route show default | awk '{print $5}')" link | awk -F 'SSID: ' '/SSID/ {print $2}')

if [[ "$network_status" == "up" ]]; then
   network_active="📶 "
else
   network_active="✘ Disconnected"
fi

# battery
battery_charge=$(cat /sys/class/power_supply/BAT*/capacity)
battery_status=$(cat /sys/class/power_supply/BAT*/status)

if [[ $battery_status == "Charging" ]]; then
    is_battery_charging="⚡ "
else
    is_battery_charging=""
fi

# windows
WINDOWS_LIST=$(swaymsg -t get_tree | jq -r '
  [.nodes[].nodes[] | select(.type == "workspace") |
    {num: .num, apps: [recurse(.nodes[]?) | select(.type == "con" and .app_id?) | .app_id] }
  ] | map(select(.apps | length > 0)) | sort_by(.num) | map("\(.num): \(.apps | join(" "))") | .[]
' | tr '\n' ' ')

# Output formatted JSON for swaybar
echo "$WINDOWS_LIST | $time | $date | $network_active$ssid | $audio_active $audio_volume% | $is_battery_charging🔋 $battery_charge% "

# Refresh every second
sleep 1

done
