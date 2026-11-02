#!/bin/bash

read -p "Enter array size: " n

for ((i=0; i<n; i++))
do
    read -p "Enter element $((i+1)): " arr[$i]
done

read -p "Enter element to search: " key

found=0

for ((i=0; i<n; i++))
do
    if [ "${arr[$i]}" -eq "$key" ]; then
        echo "Element found at position $((i+1))"
        found=1
        break
    fi
done

if [ "$found" -eq 0 ]; then
    echo "Element not found"
fi
