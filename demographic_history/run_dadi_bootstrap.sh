#!/bin/bash -l

#SBATCH -A <project_name>
#SBATCH -J dadi_bootstrap
#SBATCH -p shared -n 20
#SBATCH -t 4:00:00


conda activate dadi-cli
echo "Activate dadi-cli env check"

python3 dadi_bootstrap.py > dadi_bootsrap_1000_result.txt
