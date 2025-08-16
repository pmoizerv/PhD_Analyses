#!/bin/bash -l
#SBATCH -A snic2021-22-452
#SBATCH -J run_sofos_fsfs
#SBATCH -p core -n 4
#SBATCH -t 2:00:00

module load bioinfo-tools
module load bcftools
module load R_packages

# Usage: sbatch run_sofos_fsfs.sh vcf sofos_params rescale_size 1=folded/0=unfolded

# vcf file containing both biallelic SNPs and invariant sites
vcf=$1
# alpha and beta parameters of folded SFS
params=$2
# Rescale size (Diploid= No. of samples x 2)
size=$3
# Output SFS type
type=$4
# List of samples from the focal population
pop=$5

dir=$(pwd)
echo "output saved to $dir"

vcf_base=$(basename -s .vcf $vcf)
pop_base=$(basename -s _sample_ID.txt $pop)

cp $vcf $SNIC_TMP
cp $params $SNIC_TMP 
cp $pop $SNIC_TMP 

cd $SNIC_TMP
ls *

# 1. Extract values obtained by get_sofos_parameters.R 
alpha=$(cut -d' ' -f1 $SNIC_TMP/$params) 
beta=$(cut -d' ' -f2 $SNIC_TMP/$params) 

# 2. Subset vcf to only keep samples from a single population
bcftools view --samples-file $SNIC_TMP/$pop $SNIC_TMP/$vcf > $SNIC_TMP/$vcf_base"."$pop_base".vcf"

# 3. Rescale SFS using SoFoS
if [ $type -eq 1 ]
  then
    sofos -f -a $alpha -b $beta -n $size -v $SNIC_TMP"/"$vcf_base".vcf" > $SNIC_TMP"/"$vcf_base"."$pop_base".rescale."$size".fsfs.sofos"
fi

if [ $type -eq 0 ]
  then
    sofos -u -a $alpha -b $beta -n $size -r -v $SNIC_TMP"/"$vcf_base".vcf" > $SNIC_TMP"/"$vcf_base"."$pop_base".rescale."$size".sfs.sofos"
fi

ls *

cp $SNIC_TMP"/"$vcf_base"."$pop_base".rescale."$size".fsfs.sofos" $dir
cp $SNIC_TMP/$vcf_base"."$pop_base".vcf" $dir

cd $dir