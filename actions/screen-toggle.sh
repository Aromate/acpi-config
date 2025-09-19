#!/bin/sh
# Screen and keyboard backlight toggle control script

# Find screen backlight device
BACKLIGHT=$(find /sys/class/backlight -maxdepth 1 -type l | head -n 1)

if [ -z "$BACKLIGHT" ]; then
    logger "ACPI: No backlight device found"
    exit 1
fi

# Check if bl_power interface exists
if [ ! -f "$BACKLIGHT/bl_power" ]; then
    logger "ACPI: bl_power interface not available for $BACKLIGHT"
    exit 1
fi

# Find keyboard backlight device
KBD_BACKLIGHT=$(find /sys/class/leds -maxdepth 1 -name "*::kbd_backlight" -type l | head -n 1)

# Toggle bl_power: 0 = on, 1 = off
POWER=$(cat "$BACKLIGHT/bl_power")
if [ "$POWER" -eq 0 ]; then
    # Turn off screen
    echo 1 > "$BACKLIGHT/bl_power"
    logger "ACPI: Screen turned off"

    # Turn off keyboard backlight if it exists
    if [ -n "$KBD_BACKLIGHT" ] && [ -f "$KBD_BACKLIGHT/brightness" ]; then
        echo 0 > "$KBD_BACKLIGHT/brightness"
        logger "ACPI: Keyboard backlight turned off"
    fi
else
    # Turn on screen
    echo 0 > "$BACKLIGHT/bl_power"
    logger "ACPI: Screen turned on"

    # Turn on keyboard backlight if it exists (restore to low level)
    if [ -n "$KBD_BACKLIGHT" ] && [ -f "$KBD_BACKLIGHT/brightness" ]; then
        MAX_KBD=$(cat "$KBD_BACKLIGHT/max_brightness" 2>/dev/null || echo 3)
        # Set to 1/3 of max brightness as default
        DEFAULT_KBD=$((MAX_KBD / 3))
        [ "$DEFAULT_KBD" -eq 0 ] && DEFAULT_KBD=1
        echo $DEFAULT_KBD > "$KBD_BACKLIGHT/brightness"
        logger "ACPI: Keyboard backlight restored to $DEFAULT_KBD"
    fi
fi