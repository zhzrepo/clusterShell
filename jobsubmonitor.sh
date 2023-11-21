#!/bin/bash

##-----变量说明------
#       i：循环计数变量
#   PFLAG：进行数据处理的标记
#     num：循环上限
# coreNum：运行需要的核数
i=1
PFLAG="f"
PROGRAMNAME=$1
JOBNAME=$2
nodes=$3
cores=$4
num=$5

function check_files() {
    local num_files=$1
	local newSize=-1
	local oldSize=-2

    while [[ $(ls nrf*.mat 2>/dev/null | wc -l) -ne $num_files || $newSize -ne $oldSize ]]
    do
		oldSize=$newSize
        newSize=$(du -b nrf*.mat 2>/dev/null | awk '{sum += $1} END {print sum}')
        sleep 1
    done
}

function subfile()
{
cat <<EOF >sub.psb
# #PBS -N $JOBNAME$i
# #PBS -l nodes=$nodes:ppn=$cores
# #PBS -q normal
# #PBS -j eo
# NNODES=\`sort -u \${PBS_NODEFILE} | cat | wc -l\`
# NCPUS=\`cat \${PBS_NODEFILE} | wc -l\`
# echo "Node number:" \$NNODES
# echo "CPU number:" \$NCPUS
# cd \$PBS_O_WORKDIR
# mpiexec -np \${NCPUS} -hostfile \$PBS_NODEFILE ./$PROGRAMNAME
#!/bin/bash
#SBATCH -J test
#SBATCH -p high
#SBATCH -N 1
#SBATCH -n 1
#SBATCH --ntasks-per-node=1
mpirun -np $SLURM_NTASKS $PROGRAMNAME

EOF
}

function JOBSUB()
{
    subfile
    qsub "sub.psb"
    PFLAG="t"
}

while [ $i -le $num ]
do
    JOBID=$(qstat | grep $JOBNAME$i | awk '{print $1}')
    STAT=$(qstat | grep $JOBNAME$i | awk '{print $5}')

    if [ "$PFLAG" == "t" -a "$STAT" != "R" -a "$STAT" != "Q" ]
    then
        check_files $cores
        sleep 1
        ./MatProcess 0 $(( $cores-1 ))
        mv "data.mat" "data$i.mat"
        # tar -zcf "$i$(date +%m%d%y%H%M).tar.gz" nrf*
        rm -rf nrf*.mat data.mat
        PFLAG="f"
        i=$(( $i+1 ))
    fi

    if [ $i -le $num -a "$PFLAG" == "f" -a "$STAT" != "R" -a "$STAT" != "Q" ]
    then
        JOBSUB
    fi
    sleep 1
done

tar -zcf "$i$(date +%m%d%y%H%M).tar.gz" data*