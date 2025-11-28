#!/bin/bash

echo "======================================"
echo "Building Conway's Game of Life..."
echo "======================================"

echo ""
echo "[1/2] Assembling..."
nasm -f elf64 game_of_life.asm -o game_of_life.o

if [ $? -ne 0 ]; then
    echo "ERROR: Assembly failed!"
    exit 1
fi
echo "Assembly successful!"

echo ""
echo "[2/2] Linking..."
gcc -o game_of_life game_of_life.o -no-pie

if [ $? -ne 0 ]; then
    echo "ERROR: Linking failed!"
    exit 1
fi
echo "Linking successful!"

echo ""
echo "======================================"
echo "Build complete!"
echo "======================================"
echo ""
echo "Run with: ./game_of_life"
echo ""

rm -f game_of_life.o
