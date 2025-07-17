#!/bin/bash -l

#SBATCH -A <project_name>
#SBATCH -J dd_1d
#SBATCH -p shared
#SBATCH -t 5:00:00
#SBATCH -n 20

conda activate dadi-cli

# example run: for i in *sfs; do for j in two three neutral bottle; do sbatch dadi_1d.sh ${i} ${j}; done; done

echo "The spectrum is for ${1} with model ${2}"

./run_all_1d.sh --sfs ${1} --models ${2}

