#!/bin/bash

# Check if sufficient input parameters are provided
if [ "$#" -ne 6 ]; then
    echo "Usage: $0 <PROGRAMNAME> <JOBNAME> <nodes> <cores> <num_samples> <M>"
    exit 1
fi

# Retrieve program name, job name, nodes, cores, num_samples, and M from input arguments
PROGRAMNAME=$1
JOBNAME=$2
nodes=$3     # Number of nodes
cores=$4     # Number of cores per node
num_samples=$5    # Number of iterations (samples) for each task
M=$6              # Number of macroparticles

# Display job details
echo "Starting CAIN simulations with nodes: $nodes and cores per node: $cores"
echo "Number of samples per task: $num_samples"
echo "Number of macroparticles per task: $M"

# Function to generate the sub.batch file
function subfile() {
cat <<EOF >sub.batch
#!/bin/bash
#SBATCH --job-name=$JOBNAME
#SBATCH --partition=ssmb          # Select partition
#SBATCH --nodes=$nodes
#SBATCH --ntasks-per-node=$cores

mpirun -np \${SLURM_NTASKS} ./$PROGRAMNAME $num_samples $M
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
#SBATCH --dependency=afterok:${JOB_ID}  # Ensure this runs after the job completes

# Merge all Total_X_ray_Gaussian_*.txt files into one
cat Total_X_ray_Gaussian_*.txt > Total_X_ray_Gaussian.txt

# Delete all except one cain_output and scatter file
for file in cain_output* scatter*; do
    if [[ $file != "cain_output0.log" && $file != "scatter0.i" ]]; then
        rm "$file"
    fi
done

# Optionally, clean up individual task files
rm Total_X_ray_Gaussian_*.txt X_ray* cain_output* scatter*

echo "Merging completed. Results saved to Total_X_ray_Gaussian.txt"
EOF

# Submit the merge job that depends on the successful completion of the previous job array
sbatch merge.batch
