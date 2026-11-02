#!/bin/bash

find_max_min()
{
    max=$1
    min=$1

    for num in "$@"
    do
        if [ "$num" -gt "$max" ]; then
            max=$num
        fi

        if [ "$num" -lt "$min" ]; then
            min=$num
        fi
    done

    echo "Maximum = $max"
    echo "Minimum = $min"
}

read -p "Enter five numbers: " a b c d e

find_max_min "$a" "$b" "$c" "$d" "$e"
