#!/bin/bash
#SBATCH --job-name=cain_sim
#SBATCH --partition=ssmb          # 分区选择
#SBATCH --ntasks=1                # 每个任务只运行一个实例
#SBATCH --cpus-per-task=1         # 每个任务使用1个CPU核
#SBATCH --array=0-$1              # 作业数组，使用输入参数指定的数组大小

# 从输入参数中获取 num_samples 和 M 值
num_samples=$2    # 从第二个参数获取 for 循环次数
M=$3              # 从第三个参数获取宏粒子数

# 运行你的 Bash 脚本，并传递 num_samples 和 M 值
bash CAIN_Gauss.sh $num_samples $M
