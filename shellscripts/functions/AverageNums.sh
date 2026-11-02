#!/bin/bash

average()
{
    sum=0

    for num in "$@"
    do
        sum=$((sum + num))
    done

    echo "Average = $((sum / $#))"
}

read -p "Enter three numbers: " a b c

average "$a" "$b" "$c"
