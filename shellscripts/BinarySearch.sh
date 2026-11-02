#!/bin/bash

read -p "Enter array size: " n

echo "Enter elements in sorted order:"

for ((i=0; i<n; i++))
do
    read -p "Enter element $((i+1)): " arr[$i]
done

read -p "Enter element to search: " key

low=0
high=$((n-1))
found=0

while [ "$low" -le "$high" ]
do
    mid=$(((low + high) / 2))

    if [ "${arr[$mid]}" -eq "$key" ]; then
        echo "Element found at position $((mid+1))"
        found=1
        break
    elif [ "${arr[$mid]}" -lt "$key" ]; then
        low=$((mid + 1))
    else
        high=$((mid - 1))
    fi
done

if [ "$found" -eq 0 ]; then
    echo "Element not found"
fi
