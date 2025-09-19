#!/bin/sh
# Brightness control script

# Find the first available backlight device
BACKLIGHT=$(find /sys/class/backlight -maxdepth 1 -type l | head -n 1)

if [ -z "$BACKLIGHT" ]; then
    logger "ACPI: No backlight device found"
    exit 1
fi

# Get current and max brightness
CURRENT=$(cat "$BACKLIGHT/brightness")
MAX=$(cat "$BACKLIGHT/max_brightness")
STEP=$((MAX / 20))  # 5% increments

case "$1" in
    up)
        NEW=$((CURRENT + STEP))
        if [ $NEW -gt $MAX ]; then
            NEW=$MAX
        fi
        echo $NEW > "$BACKLIGHT/brightness"
        logger "ACPI: Brightness increased to $NEW/$MAX"
        ;;
    down)
        NEW=$((CURRENT - STEP))
        if [ $NEW -lt 0 ]; then
            NEW=0
        fi
        echo $NEW > "$BACKLIGHT/brightness"
        logger "ACPI: Brightness decreased to $NEW/$MAX"
        ;;
    *)
        logger "ACPI: Unknown brightness action: $1"
        ;;
esac