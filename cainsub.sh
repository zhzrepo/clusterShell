#!/bin/bash

# Check if sufficient input parameters are provided
if [ "$#" -ne 3 ]; then
    echo "Usage: $0 <array_size> <num_samples> <M>"
    exit 1
fi

# Retrieve array_size, num_samples, and M from input arguments
array_size=$1     # Array size for job
num_samples=$2    # Number of iterations for the for loop
M=$3              # Number of macroparticles

# Display job details
echo "Starting CAIN simulations with array size: $array_size"
echo "Number of samples per task: $num_samples"
echo "Number of macroparticles per task: $M"

# Function to generate the sub.batch file
function subfile() {
cat <<EOF >sub.batch
#!/bin/bash
#SBATCH --job-name=cain_sim
#SBATCH --partition=ssmb          # Select partition
#SBATCH --ntasks=$array_size      # Run tasks
#SBATCH --cpus-per-task=1         # Use 1 CPU core per task
#SBATCH --array=0-$(( $array_size - 1 ))   # Job array, based on input array size (0 to $array_size-1)

# Run your script, passing num_samples, M values, and the array task ID
bash CAIN_Gauss.sh $num_samples $M \$SLURM_ARRAY_TASK_ID
EOF
}

# Call the function to create the sub.batch file
subfile

# Submit the job and retrieve the job ID
JOB_ID=$(sbatch --parsable "sub.batch")

# Generate the final batch file for merging results
cat <<EOF >merge.batch
#!/bin/bash
#SBATCH --job-name=merge_results
#SBATCH --partition=ssmb
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --dependency=afterok:${JOB_ID}  # Ensure this runs after the job array completes

# Merge all Total_X_ray_Gaussian_${SLURM_ARRAY_TASK_ID}.txt files into one
cat Total_X_ray_Gaussian_*.txt > Total_X_ray_Gaussian.txt

# Optionally, clean up individual task files
rm Total_X_ray_Gaussian_*.txt X_ray*

echo "Merging completed. Results saved to Total_X_ray_Gaussian.txt"
EOF

# Submit the merge job that depends on the successful completion of the previous job array
sbatch merge.batch
