#!/bin/bash

##-----变量说明------
#       i：循环计数变量
#   PFLAG：进行数据处理的标记
#     num：循环上限
# RUNTIME：作业运行时间，单位s
# coreNum：运行需要的核数
i=1
PFLAG="f"
RUNTIME=900
PAUSETIME=120
PROGRAMNAME=$1
JOBNAME=$2
nodes=$3
cores=$4
num=$5


function subfile()
{
cat <<EOF >sub.psb
#PBS -N $JOBNAME$i
#PBS -l nodes=$nodes:ppn=$cores
#PBS -q normal
#PBS -j eo
NNODES=\`sort -u \${PBS_NODEFILE} | cat | wc -l\`
NCPUS=\`cat \${PBS_NODEFILE} | wc -l\`
echo "Node number:" \$NNODES
echo "CPU number:" \$NCPUS
cd \$PBS_O_WORKDIR
mpiexec -np \${NCPUS} -hostfile \$PBS_NODEFILE ./$PROGRAMNAME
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
		# sleep $PAUSETIME
		# ./MatProcess 0 $(( $cores-1 ))
		# sleep $PAUSETIME

		# FILESIZE=$(du data.mat | awk '{print $1}')
		# while [ $FILESIZE -eq 0 ]
		# do
		# 	sleep $PAUSETIME
		# 	FILESIZE=$(du data.mat | awk '{print $1}')
		# done

		sleep $PAUSETIME
		# tar -zcf "$i$(date +%m%d%y%H%M).tar.gz" data.mat
		tar -zcf "$i$(date +%m%d%y%H%M).tar.gz" nrf*
		sleep $PAUSETIME

		rm -rf *.mat

		PFLAG="f"
		i=$(( $i+1 ))
	fi

	if [ $i -le $num -a "$PFLAG" == "f" -a "$STAT" != "R" -a "$STAT" != "Q" ]
	then
		JOBSUB
	fi
	sleep $PAUSETIME
done
