#!/bin/bash
#SBATCH --job-name=cain_sim
#SBATCH --partition=ssmb          # 分区选择
#SBATCH --ntasks=1                    # 每个任务只运行一个实例
#SBATCH --cpus-per-task=1             # 每个任务使用1个CPU核
#SBATCH --array=0-9                   # 作业数组，将运行10个实例（从0到9）

# 固定 num_samples 和 M 值
num_samples=1000    # 固定的 for 循环次数
M=1000000           # 固定的宏粒子数

# 运行你的 Bash 脚本，并传递固定的 num_samples 和 M 值
bash CAIN_Gauss.sh $num_samples $M
