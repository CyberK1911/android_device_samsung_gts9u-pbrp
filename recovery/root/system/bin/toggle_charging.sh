#!/system/bin/sh
# Toggle charging on Samsung Galaxy Tab S9 Ultra 5G (gts9u)
# batt_slate_mode: 0 = charging enabled, 1 = charging disabled
if [ "$1" = "1" ]; then
    echo 0 > /sys/class/power_supply/battery/batt_slate_mode
    echo 100 > /sys/class/power_supply/battery/siop_level
else
    echo 1 > /sys/class/power_supply/battery/batt_slate_mode
fi
