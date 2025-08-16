## Mapping

This folder contains scripts used to map trimmed reads to the reference genome. 

**Content:**
1. **trimmed_fastq2bam_bwa_mem.sh:** script used to map the read to the reference using bwa mem and marking duplicated reads. Alignments with mapping quality lower than 20 were skipped. Usage:

```
sbatch trimmed_fastq2bam_bwa_mem.sh reference_genome.fa R2_001.adapt.qc.trimm.fastq.gz R2_001.adapt.qc.trimm.fastq.gz 20
```

**Input:** trimmed forward and reverse reads, reference genome in fasta format. 
**Output:** *adapt.qc.trimm.fastq.gz.bam, *adapt.qc.trimm.fastq.gz.bai, *adapt.qc.trimm.fastq.gz.metrics.txt and *adapt.qc.trimm.fastq.gz.sum.txt files for each mapped pair of reads. 

2. **rename_group_bam.sh:** add read groups to bam files. Usage:

```
sbatch rename_group_bam.sh *adapt.qc.trimm.fastq.gz.bam
```
**Input:** bam files with short reads mapped to the reference genome with read groups to be renamed *adapt.qc.trimm.fastq.gz.bam. 
**Output:** read groups renamed in bam files *adapt.qc.trimm.flag.bam. 

