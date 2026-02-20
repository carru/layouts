#!/usr/bin/env bash
set -euo pipefail

# Display output names (define once so they're easy to update)
LAPTOP="eDP-1"
LG="DP-4"
TV="DP-5"
DELL="DP-1"

# Audio sink names (define once so they're easy to update)
# USB audio used for `single` and `dual`
AUDIO_USB="alsa_output.usb-0c76_USB_PnP_Audio_Device-00.analog-stereo"
# HDMI/TV audio used for `tv`
AUDIO_HDMI="alsa_output.pci-0000_00_1f.3.hdmi-stereo-extra2"

usage() {
    echo "Usage: $0 {single|dual|tv}"
    exit 1
}

switch_audio() {
    local TARGET_SINK="$1"

    # Set as the default device for new applications
    pactl set-default-sink "$TARGET_SINK"

    # Move all currently playing streams to the new device (if any)
    pactl list short sink-inputs | while read -r stream; do
        streamId=$(echo "$stream" | cut -f1)
        if [ -n "$streamId" ]; then
            pactl move-sink-input "$streamId" "$TARGET_SINK"
        fi
    done
}

do_single() {
    # 1. Switch Monitor Layout
    kscreen-doctor \
        output.${LAPTOP}.disable \
        output.${LG}.enable output.${LG}.position.0,0 \
        output.${TV}.disable \
        output.${DELL}.disable

    # 2. Switch Audio Output
    # switch_audio "$AUDIO_USB"
}

do_dual() {
    # 1. Switch Monitor Layout
    kscreen-doctor \
        output.${LAPTOP}.disable \
        output.${LG}.enable output.${LG}.priority.1 output.${LG}.position.0,0 \
        output.${TV}.disable \
        output.${DELL}.enable output.${DELL}.priority.2 output.${DELL}.position.-2560,0

    # 2. Switch Audio Output
    # switch_audio "$AUDIO_USB"
}

do_tv() {
    # 1. Switch Monitor Layout
    kscreen-doctor \
        output.${LAPTOP}.disable \
        output.${LG}.disable \
        output.${TV}.enable output.${TV}.position.0,0 \
        output.${DELL}.disable

    # 2. Switch Audio Output
    # switch_audio "$AUDIO_HDMI"
}

if [ $# -ne 1 ]; then
    usage
fi

case "$1" in
    single)
        do_single
        ;;
    dual)
        do_dual
        ;;
    tv)
        do_tv
        ;;
    -h|--help|help)
        usage
        ;;
    *)
        echo "Unknown layout: $1"
        usage
        ;;
esac
