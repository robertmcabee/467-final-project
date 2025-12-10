#!/bin/bash

R_DUTY_CYCLE="/sys/devices/platform/ff200020.pwm_rgb/r_duty_cycle"
G_DUTY_CYCLE="/sys/devices/platform/ff200020.pwm_rgb/g_duty_cycle"
B_DUTY_CYCLE="/sys/devices/platform/ff200020.pwm_rgb/b_duty_cycle"

CH_0="/sys/devices/platform/ff200000.adc/ch0_raw"
CH_1="/sys/devices/platform/ff200000.adc/ch1_raw"
CH_2="/sys/devices/platform/ff200000.adc/ch2_raw"

while true;
do
    cat $CH_0 > $R_DUTY_CYCLE
    cat $CH_1 > $G_DUTY_CYCLE
    cat $CH_2 > $B_DUTY_CYCLE
    sleep 0.01
done
