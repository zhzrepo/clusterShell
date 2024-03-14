#!/bin/bash

##-----变量说明------
#       i：循环计数变量
#   PFLAG：进行数据处理的标记
#     num：循环上限
# coreNum：运行需要的核数
i=1
JOB_ID=""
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

    while [[ $(ls nrf*.bin 2>/dev/null | wc -l) -ne $num_files || $newSize -ne $oldSize ]]
    do
		oldSize=$newSize
        newSize=$(du -b nrf*.bin 2>/dev/null | awk '{sum += $1} END {print sum}')
        sleep 1
    done
}

function subfile()
{
cat <<EOF >sub.batch
#!/bin/bash
#SBATCH -J $JOBNAME$i
#SBATCH -p ssmb
#SBATCH -N $nodes
#SBATCH --ntasks-per-node=$cores

mpirun -np \${SLURM_NTASKS} $PROGRAMNAME
EOF
}

function JOBSUB()
{
    subfile
    JOB_ID=$(sbatch --parsable "sub.batch")
    PFLAG="t"
}

while [ $i -le $num ]
do
    # JOBID=$(squeue | grep $JOBNAME$i | awk '{print $1}')
    # STAT=$(squeue | grep $JOBNAME$i | awk '{print $5}')
    STAT=$(squeue -j $JOB_ID -o "%.2t" | tail -n 1)

    if [ "$PFLAG" == "t" -a "$STAT" != "R" -a "$STAT" != "PD" ]
    then
        check_files $cores
        sleep 1
        ./processBinFile 0 $(( $cores-1 ))
        mv "data.bin" "data$i.bin"
        # tar -zcf "$i$(date +%m%d%y%H%M).tar.gz" nrf*
        rm -rf nrf*.bin data.bin
        PFLAG="f"
        i=$(( $i+1 ))
    fi

    if [ $i -le $num -a "$PFLAG" == "f" -a "$STAT" != "R" -a "$STAT" != "PD" ]
    then
        JOBSUB
    fi
    sleep 1
done

tar -zcf "$i$(date +%m%d%y%H%M).tar.gz" data*