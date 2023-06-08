#!/bin/bash

# Function to update values in DetectorConstruction.cc
update_values() {
  local dir=$1
  local m_RMax=$2

  sed -i "72s/.*/  G4double m_RMax = $m_RMax*cm;/" "src/DetectorConstruction.cc"

  echo "m_RMax value updated in 'src/DetectorConstruction.cc'."
}

# Ask the user for the name of the input file
read -p "Enter the name of the input file: " inputFile

# Set the input field separator to a space
IFS=' '

<<<<<<< HEAD
# Read directory names, C_RMin, C_z and C_cz from input file
while IFS=' ' read -r dir m_RMax; do
=======
# Read the values for bareName, branchName, node, cores, and num from the input file
read -r bareName branchName < "$inputFile"
read -r node cores num < "$inputFile"

# Read directory names, C_RMin, C_z, and C_cz from the remaining lines of the input file
while read -r dir m_RMax; do
>>>>>>> origin/main
  # Create directory and copy .mat files
  mkdir "$dir"
  cd "$dir"
  echo "Directory '$dir' created."
  cp ../GammaDataFromCain/*.mat .
  echo "Copied .mat files into '$dir'."

  # Initialize git repository and pull branch from bare directory
  git init
  git remote add origin "../$bareName"
  git pull origin "$branchName"

  # Replace InputProgramName with the name of the project in CMakeLists.txt
  sed -i "s/InputProgramName/$dir/g" CMakeLists.txt
<<<<<<< HEAD
  
  # Change C_RMin, C_z and C_cz values in DetectorConstruction.cc
  sed -i "72s/.*/  G4double m_RMax = $m_RMax*mm;/" "src/DetectorConstruction.cc"

  echo "m_RMax value updated in '$dir/src/DetectorConstruction.cc'."
  
  # Navigate to Build subdirectory and run cmake and make commands
=======

  # Update values in DetectorConstruction.cc
  update_values "$dir" "$m_RMax"

  # Create and navigate to the Build subdirectory and run cmake and make commands
  mkdir Build
>>>>>>> origin/main
  cd Build
  cmake -DCMAKE_C_COMPILER=mpicc -DCMAKE_CXX_COMPILER=mpicxx ..
  make -j32
  echo "Make command run in '$dir/Build'."

  # Run jobsubmonitor.sh command
  nohup jobsubmonitor.sh "$dir" "$dir" "$node" "$cores" "$num" &> job.log &

  # Navigate back up to the parent directory
  cd "../../"
done < <(tail -n +3 "$inputFile")
