#!/bin/bash

read -p "Enter the no of terms: " n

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
