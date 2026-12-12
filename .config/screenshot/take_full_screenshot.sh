#!/bin/sh

screenshots_directory=~/Pictures/Screenshots
mkdir -p $screenshots_directory
current_date=$(date +%Y%m%d-%H%M%S)
screenshot_path=$screenshots_directory/${current_date}.png
focused_output=$(swaymsg -t get_outputs | jq -r '.[] | select(.focused) | .name')
grim -o "$focused_output" - | tee "$screenshot_path" | wl-copy
notify-send -t 2500 'Screenshot' $screenshot_path
