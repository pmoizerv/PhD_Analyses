#!/bin/bash -l
#SBATCH -A naiss2023-5-68
#SBATCH -p core -n 8
#SBATCH -t 48:00:00
#SBATCH -J run_filter_sites

# This script is used to filter out the lines in Pixy's output where the nb of sites considered is < than 50/100/200

# Usage: sbatch run_filter_sites.sh

for subset in 50 100 200

do
    mkdir $subset
    awk '{if ($6 >= '$subset') print $1 , $2 , $3 , $4 , $5 , $6 , $7 , $8 , $9, $10}' Pixy_all_pos_degenotate_4fold.txt > $subset/Pixy_4fold_subset_$subset.txt
    awk 'BEGIN{OFS="	"} {print  $1 , $2 , $3 , $4 , $5 , $6 , $7 , $8 , $9, $10}' $subset/Pixy_4fold_subset_$subset.txt > $subset/Pixy_4fold_subset_${subset}_2.txt
    rm $subset/Pixy_4fold_subset_$subset.txt ; mv $subset/Pixy_4fold_subset_${subset}_2.txt $subset/Pixy_4fold_subset_$subset.txt
    cut -f 10 $subset/Pixy_4fold_subset_$subset.txt > $subset/Pixy_4fold_subset_${subset}_pos_names
    grep -f $subset/Pixy_4fold_subset_${subset}_pos_names Pixy_all_pos_degenotate_0fold.txt > $subset/Pixy_0fold_subset_$subset.txt

done
