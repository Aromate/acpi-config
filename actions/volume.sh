#!/bin/sh
# Volume control script with better compatibility

# Debug logging
logger "ACPI: Volume script called with action: $1"

# Function: Control volume using ALSA
alsa_control() {
    case "$1" in
        up)
            # Try different control names
            amixer -q sset Master 5%+ unmute 2>/dev/null || \
            amixer -q sset PCM 5%+ unmute 2>/dev/null || \
            amixer -q sset Speaker 5%+ unmute 2>/dev/null
            logger "ACPI: Volume increased by 5% (ALSA)"
            ;;
        down)
            amixer -q sset Master 5%- 2>/dev/null || \
            amixer -q sset PCM 5%- 2>/dev/null || \
            amixer -q sset Speaker 5%- 2>/dev/null
            logger "ACPI: Volume decreased by 5% (ALSA)"
            ;;
        mute)
            # Get current mute state and toggle
            if amixer get Master | grep -q '\[off\]'; then
                amixer -q sset Master unmute 2>/dev/null
                amixer -q sset Speaker unmute 2>/dev/null
                amixer -q sset PCM unmute 2>/dev/null
                logger "ACPI: Volume unmuted (ALSA)"
            else
                amixer -q sset Master mute 2>/dev/null
                logger "ACPI: Volume muted (ALSA)"
            fi
            ;;
    esac
}

# Function: Control volume using PulseAudio
pulse_control() {
    case "$1" in
        up)
            pactl set-sink-volume @DEFAULT_SINK@ +5%
            pactl set-sink-mute @DEFAULT_SINK@ 0  # Ensure unmute
            logger "ACPI: Volume increased by 5% (PulseAudio)"
            ;;
        down)
            pactl set-sink-volume @DEFAULT_SINK@ -5%
            logger "ACPI: Volume decreased by 5% (PulseAudio)"
            ;;
        mute)
            pactl set-sink-mute @DEFAULT_SINK@ toggle
            logger "ACPI: Volume mute toggled (PulseAudio)"
            ;;
    esac
}

# Main logic: Try available audio systems
if command -v pactl >/dev/null 2>&1 && pactl info >/dev/null 2>&1; then
    # PulseAudio is running
    pulse_control "$1"
elif command -v amixer >/dev/null 2>&1; then
    # Use ALSA
    alsa_control "$1"
else
    logger "ACPI: No audio control utility found"
    exit 1
fi

# Optional: Show notification (if notification system available)
if command -v notify-send >/dev/null 2>&1; then
    case "$1" in
        up|down)
            # Get current volume
            if command -v pactl >/dev/null 2>&1; then
                VOL=$(pactl get-sink-volume @DEFAULT_SINK@ | grep -Po '\d+%' | head -1)
            elif command -v amixer >/dev/null 2>&1; then
                VOL=$(amixer get Master | grep -Po '\d+%' | head -1)
            fi
            [ -n "$VOL" ] && notify-send -t 1000 -h string:x-canonical-private-synchronous:audio "Volume: $VOL"
            ;;
        mute)
            notify-send -t 1000 -h string:x-canonical-private-synchronous:audio "Mute toggled"
            ;;
    esac
fi