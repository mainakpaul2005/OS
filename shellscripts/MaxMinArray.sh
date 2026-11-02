#!/bin/bash

read -p "Enter array size: " n

for ((i=0; i<n; i++))
do
    read -p "Enter element $((i+1)): " arr[$i]
done

max=${arr[0]}
min=${arr[0]}

for ((i=1; i<n; i++))
do
    if [ "${arr[$i]}" -gt "$max" ]; then
        max=${arr[$i]}
    fi

    if [ "${arr[$i]}" -lt "$min" ]; then
        min=${arr[$i]}
    fi
done

echo "Maximum = $max"
echo "Minimum = $min"
