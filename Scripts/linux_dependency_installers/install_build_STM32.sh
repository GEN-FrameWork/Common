#!/bin/sh

# Install dependencies (STM32 / Cortex-M bare-metal cross build)

apt-get update
echo "-----------------------------------------------------------------------"
echo "Compiler and Debugger"
echo "Compilers C++"
apt-get install build-essential -y
echo "STM32 / Cortex-M bare-metal cross-compiler"
apt-get install gcc-arm-none-eabi libnewlib-arm-none-eabi libstdc++-arm-none-eabi-newlib libstdc++-arm-none-eabi-dev -y
echo "cmake"
apt-get install cmake -y
echo "ccache"
apt-get install ccache -y
echo "Compiler"
apt-get install g++ -y
echo "Debugger"
apt-get install gdb-multiarch -y
echo "Compiler script"
apt-get install make -y
echo "Compiler script"
apt-get install ninja-build -y
echo "rsync"
apt-get install rsync -y
echo "Zip compression"
apt-get install zip -y
echo "-----------------------------------------------------------------------"
apt --fix-broken install -y
