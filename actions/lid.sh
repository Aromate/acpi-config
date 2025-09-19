#!/bin/sh
# Lid open/close handler

# 查找背光设备
BACKLIGHT=$(find /sys/class/backlight -maxdepth 1 -type l | head -n 1)
STATE_FILE="/tmp/acpi-lid-brightness"

if [ -z "$BACKLIGHT" ]; then
    logger "ACPI: No backlight device found for lid action"
    exit 1
fi

case "$1" in
    close)
        # 保存当前亮度并关闭屏幕
        CURRENT=$(cat "$BACKLIGHT/brightness")
        if [ "$CURRENT" -gt 0 ]; then
            echo $CURRENT > "$STATE_FILE"
            echo 0 > "$BACKLIGHT/brightness"
            logger "ACPI: Lid closed - screen off (saved brightness: $CURRENT)"
        fi
        # 如果支持电源控制
        if [ -f "$BACKLIGHT/bl_power" ]; then
            echo 1 > "$BACKLIGHT/bl_power"
        fi
        ;;
    open)
        # 恢复屏幕亮度
        if [ -f "$STATE_FILE" ]; then
            RESTORE=$(cat "$STATE_FILE")
            echo $RESTORE > "$BACKLIGHT/brightness"
            rm -f "$STATE_FILE"
            logger "ACPI: Lid opened - screen restored (brightness: $RESTORE)"
        else
            # 如果没有保存的状态，设置为50%亮度
            MAX=$(cat "$BACKLIGHT/max_brightness")
            RESTORE=$((MAX / 2))
            echo $RESTORE > "$BACKLIGHT/brightness"
            logger "ACPI: Lid opened - screen set to 50% brightness"
        fi
        # 如果支持电源控制
        if [ -f "$BACKLIGHT/bl_power" ]; then
            echo 0 > "$BACKLIGHT/bl_power"
        fi
        ;;
    *)
        logger "ACPI: Unknown lid action: $1"
        ;;
esac