#!/bin/bash

read -p "Enter array size: " n

for ((i=0; i<n; i++))
do
    read -p "Enter element $((i+1)): " arr[$i]
done

echo -n "Reversed array: "

for ((i=n-1; i>=0; i--))
do
    echo -n "${arr[$i]} "
done

echo
