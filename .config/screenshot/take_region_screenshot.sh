#!/bin/sh

screenshots_directory=~/Pictures/Screenshots
mkdir -p $screenshots_directory
current_date=$(date +%Y%m%d-%H%M%S)
screenshot_path=$screenshots_directory/${current_date}.png
slurp | grim -g - - | tee $screenshot_path | wl-copy
notify-send -t 2500 'Screenshot' $screenshot_path
