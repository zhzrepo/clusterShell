#!/bin/bash

# Define the source directory where the Build folders are located
src_dir="/public/home/zhz/g4work/VIGAS"

# Define the destination directory where the tar.gz files will be moved to
dest_dir="$HOME/scpfile"

# Loop through all the Build folders whose parent folder name starts with "Collimator"
for build_dir in "$src_dir"/Collimator*/Build; do
  # Get the name of the parent folder of the Build folder
  parent_dir=$(dirname "$build_dir")
  parent_name=$(basename "$parent_dir")
  # Exclude the "Collimator-Bare" folder
  if [ "$parent_name" = "Collimator-Bare" ]; then
    continue
  fi
  # Find all nrf*.mat files in the Build folder
  mat_files=$(find "$build_dir" -name 'nrf*.mat')
  # If nrf*.mat files are found, compress them into a tar.gz file and move it to the destination directory
  if [ -n "$mat_files" ]; then
    tar_file="$dest_dir/$parent_name.tar.gz"
    tar -czvf "$tar_file" $mat_files
  fi
done
