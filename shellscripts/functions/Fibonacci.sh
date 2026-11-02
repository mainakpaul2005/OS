#!/bin/bash

fibonacci()
{
    n=$1
    a=0
    b=1

    for ((i=1; i<=n; i++))
    do
        echo -n "$a "
        c=$((a + b))
        a=$b
        b=$c
    done

    echo
}

read -p "Enter number of terms: " n

fibonacci "$n"
