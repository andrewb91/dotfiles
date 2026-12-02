#!/usr/bin/env bash

if ! hyprctl reload; then
    notify-send -u critical "Hyprland" "Reload failed!"
    exit 1
fi
