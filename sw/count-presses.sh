#!/bin/bash

BUTTON_STATE="/sys/devices/platform/ff200030.button/state"
LED_PATTERN="/sys/devices/platform/ff200040.led/pattern_selection"

prev_state=""
count=-1 # the first run counts as a state change

while true; do
    # sync hw devices
    state=$(cat "$LED_PATTERN")
    echo "$state" > "$BUTTON_STATE"

    # print when the state changes
    if [ "$state" != "$prev_state" ]; then
        ((count+=1))
        echo "You pressed the button $count times."
        prev_state="$state"
    fi

    sleep 0.01
done