#!/bin/bash

bareName=$1
BranchName=$2
ProjectName=$3


git init
git remote add origin ../$bareName
git pull origin $BranchName

mkdir Build
cd Build

LINE1=$(grep -n InputProgramName ../CMakeLists.txt | grep add_executable | cut -d ":" -f 1)
LINE2=$(grep -n InputProgramName ../CMakeLists.txt | grep target_link_libraries | cut -d ":" -f 1)
#LINE3=$(grep -n InputProgramName ../CMakeLists.txt | grep install | cut -d ":" -f 1)

SEDCOMMAND="s/InputProgramName/$ProjectName/g"

sed -i $LINE1$SEDCOMMAND ../CMakeLists.txt
sed -i $LINE2$SEDCOMMAND ../CMakeLists.txt
#sed -i $LINE3$SEDCOMMAND ../CMakeLists.txt

cmake -DCMAKE_C_COMPILER=mpicc -DCMAKE_CXX_COMPILER=mpicxx ..
make -j32
