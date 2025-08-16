#!/bin/bash -l

#SBATCH -A project_name
#SBATCH -J anchor_maf_to_vcf_etc
#SBATCH -p core -n 5
#SBATCH -t 1-00:00:00


# Turn maf file to vcf
module load bioinfo-tools
module load bcftools htslib

script_dir=$1
input_dir=$2
out_dir=$3
ref_fasta=$4
out_maf=$5
query_fasta=$6


${script_dir}/tassel-5-standalone/run_pipeline.pl -Xmx60G -debug -MAFToGVCFPlugin -referenceFasta ${input_dir}/${ref_fasta} -mafFile ${input_dir}/${out_maf} -sampleName my_sample_name -gvcfOutput ${out_dir}/out_AnchorWave_maf_to.gvcf -fillGaps false > ${out_dir}/outputMafToGVCF.txt

echo "maf_to_gvcf done"
cd out_dir

bcftools convert --gvcf2vcf -f ${ref_fasta} --write-index -o out_AnchorWave_maf_to.vcf.gz out_AnchorWave_maf_to.gvcf
tabix out_AnchorWave_maf_to.vcf.gz
echo "gvcf_to_vcf done"

# Turn maf to bam. See that the script is in place, otherwise replace the path below
module load AnchorWave python/3.10.8 perl_modules/5.26.2 R_packages/4.1.1
module load samtools

python2 /sw/bioinfo/AnchorWave/1.1.1/rackham/scripts/maf-convert sam ${out_maf} | sed 's/[0-9]\+H//g' > out.sam
cat out.sam | samtools view -O BAM --reference ${ref_fasta} - | samtools sort - > out.bam
samtools out.bam
rm out.sam

echo "maf_to_bam done"

# Switch ref and query. In this case, Lten and Ltri

cat ${out_maf} | python2 /sw/bioinfo/AnchorWave/1.1.1/rackham/scripts/anchorwave-maf-swap.py > out_SWAPPED.maf
python2 /sw/bioinfo/AnchorWave/1.1.1/rackham/scripts/maf-convert sam out_SWAPPED.maf | sed 's/[0-9]\+H//g' > out_SWAPPED.sam
samtools view -O BAM --reference ${query_fasta} out_SWAPPED.sam | samtools sort - > out_SWAPPED.bam
samtools index out_SWAPPED.bam
rm out_SWAPPED.sam
echo "swapping ref to query done"
