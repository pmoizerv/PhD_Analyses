#!/bin/bash -l

#SBATCH -A naiss2025-5-89
#SBATCH -J dd_2d
#SBATCH -p shared
#SBATCH -t 3-00:00:00
#SBATCH -n 50

#conda init
# Dependent on dadi_simple.py
# example usage:
# for i in split_growth vic_nomig split_growth_S split_growth_S_set split_no_growth split_two_epoch no_mig_size founder_nomig; do
# for j in pop1-pop2.sfs; do
# sbatch dadi_2d.sh ${j} ${i}; done; done

# Note: You can add "--fixinbreed-vic_nomig 0.7 0.6" (or any other model) to "run_dadi_2D.sh" if you want to fix the inbreeding coefficient

conda activate dadi-cli

base=$(basename ${1} .sfs)
model=${2}

echo "Running model ${2} on populations ${1}"
mkdir -p results_${base}/

bash run_dadi_2D_outcrossing_vs_outcrossing.sh ${base} ${model} > results_${base}/dadi_output_${base}_${model}_plausible_F

echo "Done! Running model ${2} on populations ${1}"
