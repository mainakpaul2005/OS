#!/bin/bash

read -p "Enter a number: " n

temp=$n
digits=${#n}
sum=0

while [ "$temp" -gt 0 ]
do
    digit=$((temp % 10))
    power=1

    for ((i=1; i<=digits; i++))
    do
        power=$((power * digit))
    done

    sum=$((sum + power))
    temp=$((temp / 10))
done

if [ "$sum" -eq "$n" ]; then
    echo "$n is an Armstrong number"
else
    echo "$n is not an Armstrong number"
fi
