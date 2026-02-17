#!/bin/bash

# 1. Switch Monitor Layout
kscreen-doctor \
    output.eDP-1.disable \
    output.DP-4.enable output.DP-4.priority.1 output.DP-4.position.0,0 \
    output.DP-5.disable \
    output.DP-7.enable output.DP-7.priority.2 output.DP-7.position.-2560,0

# 2. Switch Audio Output
# Define the target sink
TARGET_SINK="alsa_output.usb-Solid_State_System_Co._Ltd._USB_Audio-00.analog-stereo"

# Set as the default device for new applications
pactl set-default-sink "$TARGET_SINK"

# Move all currently playing streams (like Spotify/YouTube) to the new device
pactl list short sink-inputs | while read stream; do
    streamId=$(echo $stream | cut -f1)
    pactl move-sink-input "$streamId" "$TARGET_SINK"
done
