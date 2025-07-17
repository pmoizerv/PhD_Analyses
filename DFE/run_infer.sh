#!/bin/bash -l

#SBATCH -A <project_name>
#SBATCH -J inferun
#SBATCH -p shared
#SBATCH --mem=50GB
#SBATCH -t 5:00:00

conda activate fastdfe
# for i in *csv; do python infer_dfe_fastdfe.py ${i}; done
python infer_dfe_fastdfe.py ${1}
