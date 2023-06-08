#!/bin/bash

# Ask the user for the name of the input file
read -p "Enter the name of the input file: " inputFile

# Set the input field separator to a space
IFS=' '

# Read the values for bareName, branchName, node, cores and num from the input file
read -r bareName branchName < "$inputFile"
read -r node cores num < "$inputFile"

# Read directory names, C_RMin, C_z, and C_cz from the remaining lines of the input file
while read -r dir C_RMin C_z C_cz; do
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
  
  # Replace InputProgramName with the name of the project in CMakeLists.txt
  sed -i "s/InputProgramName/$dir/g" CMakeLists.txt
  
  # Change C_RMin, C_z and C_cz values in DetectorConstruction.cc
  sed -i "70s/.*/  G4double C_RMin = $C_RMin*mm;/" "src/DetectorConstruction.cc"
  sed -i "72s/.*/  G4double C_z = $C_z*cm;/" "src/DetectorConstruction.cc"
  sed -i "73s/.*/  G4double C_cz = $C_cz*cm;/" "src/DetectorConstruction.cc"

  echo "C_RMin, C_z and C_cz values updated in '$dir/src/DetectorConstruction.cc'."
  
  # Create and navigate to Build subdirectory and run cmake and make commands
  mkdir Build
  cd Build
  cmake -DCMAKE_C_COMPILER=mpicc -DCMAKE_CXX_COMPILER=mpicxx ..
  make -j$cores
  echo "Make command run in '$dir/Build'."
  
  # Run jobsubmonitor.sh command
  nohup jobsubmonitor.sh "$dir" "$dir" $node $cores $num &>job.log &
  
  # Navigate back up to the parent directory
  cd "../../"
done < <(tail -n +3 "$inputFile")

