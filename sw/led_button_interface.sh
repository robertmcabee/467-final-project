#!/bin/bash

BUTTON_STATE="/sys/devices/platform/ff200030.button/state"
LED_PATTERN="/sys/devices/platform/ff200040.led/pattern_selection"

while true; do
    # sync hw devices
    state=$(cat "$LED_PATTERN")
    echo "$state" > "$BUTTON_STATE"

    sleep 0.05
done