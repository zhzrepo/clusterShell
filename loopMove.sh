#!/bin/bash

# Define the source directory where the Build folders are located
src_dir="/public/home/zhz/g4work/VIGAS/Polarization_Measurement"

# Define the destination directory where the tar.gz files will be created
dest_dir="$HOME/scpfile"

# Loop through all the Build folders whose parent folder name starts with "neutronModeratorCollectorR15mm"
for build_dir in "$src_dir"/neutronModeratorCollectorRMin*/Build; do
  # Get the name of the parent folder of the Build folder
  parent_dir=$(dirname "$build_dir")
  parent_name=$(basename "$parent_dir")
  # Exclude the "neutronModeratorCollectorR15mm-bare" folder
  if [ "$parent_name" = "neutronModeratorCollectorR15mm-bare" ]; then
    continue
  fi
  # Find data*.mat files in the Build folder
  data_files=$(find "$build_dir" -maxdepth 1 -name 'data*.mat')
  # Count the number of data*.mat files found
  num_files=$(echo "$data_files" | wc -w)
  
  # Check if there are data*.mat files (between 1 to 10)
  if [ $num_files -gt 0 ] && [ $num_files -le 10 ]; then
    # Create a tar.gz file containing all data*.mat files
    tar -czf "$dest_dir/$parent_name.tar.gz" -C "$build_dir" data*.mat
  fi
done
