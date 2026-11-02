#!/bin/bash

factorial()
{
    n=$1
    fact=1

    for ((i=1; i<=n; i++))
    do
        fact=$((fact * i))
    done

    echo "Factorial = $fact"
}

read -p "Enter a number: " n

factorial "$n"
