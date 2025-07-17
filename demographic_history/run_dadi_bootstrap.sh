#!/bin/bash -l

#SBATCH -A <project_name>
#SBATCH -J dadi_bootstrap
#SBATCH -p shared -n 20
#SBATCH -t 4:00:00

#module load conda
#echo "conda loaded"
#source conda_init.sh
#echo "source conda_init.sh done"
#export CONDA_ENVS_PATH=/proj/uppstore2019057/nobackup/tools/conda/
conda activate dadi-cli
echo "Activate dadi-cli env check"

python3 dadi_bootstrap.py > dadi_bootsrap_1000_result.txt
