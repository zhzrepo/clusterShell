#!/bin/bash

# Ask user to input the name of the bare directory and git branch
read -p "Enter the name of the bare directory: " bareName
read -p "Enter the name of the git branch: " branchName

# Ask user for the name of the input file
read -p "Enter the name of the input file: " inputFile

# Ask user to input the values for node, cores, and num
read -p "Enter the node to use: " node
read -p "Enter the number of cores to use: " cores
read -p "Enter the number of turns to run: " num

# Read directory names, C_RMin, C_z and C_cz from input file
while IFS=' ' read -r dir C_RMin C_z C_cz; do
  # Create directory and copy .mat files
  mkdir "$dir"
  cd "$dir"
  echo "Directory '$dir' created."
  cp ../GammaDataFromCain/*.mat .
  echo "Copied .mat files into '$dir'."
  
  # Initialize git repository and pull branch from bare directory
  git init
  git remote add origin ../$bareName
  git pull origin $branchName
  
  # Create Build directory
  mkdir Build
  
  # Replace InputProgramName with the name of the project in CMakeLists.txt
  sed -i "s/InputProgramName/$dir/g" CMakeLists.txt
  
  # Change C_RMin, C_z and C_cz values in DetectorConstruction.cc
  sed -i "70s/.*/  G4double C_RMin = $C_RMin*mm;/" "src/DetectorConstruction.cc"
  sed -i "72s/.*/  G4double C_z = $C_z*cm;/" "src/DetectorConstruction.cc"
  sed -i "73s/.*/  G4double C_cz = $C_cz*cm;/" "src/DetectorConstruction.cc"

  echo "C_RMin, C_z and C_cz values updated in '$dir/src/DetectorConstruction.cc'."
  
  # Navigate to Build subdirectory and run cmake and make commands
  cd Build
  cmake -DCMAKE_C_COMPILER=mpicc -DCMAKE_CXX_COMPILER=mpicxx ..
  make -j$cores
  echo "Make command run in '$dir/Build'."
  
  # Run jobsubmonitor.sh command
  nohup jobsubmonitor.sh "$dir" "$dir" $node $cores $num &>job.log &
  
  # Navigate back up to the parent directory
  cd "../../"
done < "$inputFile"

