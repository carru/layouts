#!/bin/bash

# 1. Switch Monitor Layout
kscreen-doctor \
    output.eDP-1.disable \
    output.DP-4.disable \
    output.DP-5.enable output.DP-5.position.0,0 \
    output.DP-7.disable

# 2. Switch Audio Output
# Define the target sink
TARGET_SINK="alsa_output.pci-0000_00_1f.3.hdmi-stereo"

# Set as the default device for new applications
pactl set-default-sink "$TARGET_SINK"

# Move all currently playing streams (like Spotify/YouTube) to the new device
pactl list short sink-inputs | while read stream; do
    streamId=$(echo $stream | cut -f1)
    pactl move-sink-input "$streamId" "$TARGET_SINK"
done
