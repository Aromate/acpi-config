#!/bin/sh
# Microphone mute control script

# Check if amixer is available
if command -v amixer >/dev/null 2>&1; then
    # Try to toggle capture (microphone) mute
    amixer -q sset Capture toggle
    STATUS=$?
    if [ $STATUS -eq 0 ]; then
        logger "ACPI: Microphone mute toggled (ALSA)"
    else
        # Some systems use different names
        amixer -q sset 'Internal Mic' toggle || \
        amixer -q sset 'Mic' toggle || \
        amixer -q sset 'Microphone' toggle
        logger "ACPI: Microphone mute toggled (ALSA alternate)"
    fi
elif command -v pactl >/dev/null 2>&1; then
    # Use PulseAudio
    pactl set-source-mute @DEFAULT_SOURCE@ toggle
    logger "ACPI: Microphone mute toggled (PulseAudio)"
else
    logger "ACPI: No audio control utility found for microphone"
fi