#!/bin/bash

# Define the source directory where the Build folders are located
src_dir="/public/home/zhz/g4work/VIGAS"

# Define the destination directory where the tar.gz files will be moved to
dest_dir="$HOME/scpfile"

# Loop through all the Build folders whose parent folder name starts with "neutronModeratorCollectorR15mm"
for build_dir in "$src_dir"/neutronModeratorCollectorR15mm*/Build; do
  echo $build_dir
  # # Get the name of the parent folder of the Build folder
  # parent_dir=$(dirname "$build_dir")
  # parent_name=$(basename "$parent_dir")
  # # Exclude the "neutronModeratorCollectorR15mm-bare" folder
  # if [ "$parent_name" = "neutronModeratorCollectorR15mm-bare" ]; then
  #   continue
  # fi
  # # Find the tar.gz file in the Build folder
  # tar_file=$(find "$build_dir" -maxdepth 1 -name '*.tar.gz')
  # # If a tar.gz file is found, move it to the destination directory and rename it
  # if [ -f "$tar_file" ]; then
  #   mv "$tar_file" "$dest_dir/$parent_name.tar.gz"
  # fi
done