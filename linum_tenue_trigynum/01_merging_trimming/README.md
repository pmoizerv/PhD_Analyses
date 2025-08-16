## Merging reads

This folder contains the files used to merge reads obtained for the same sample, and conduct adapter and quality trimming on raw Illumina short reads.

1. **merge_reads.sh:** contatenates reads from the same sample and same orientation. 
Command used to write files names in a single line so that they can be concatenated using `merge_reads.sh`. 
File `lten_ltri_dedup_sample_list.txt` lists strings common to sequences to be merged, e.g. for R1 reads. File `lten_ltri_dedup_sample_list_to_paste.txt` contains names for merged reads. 

```
echo '#!/bin/bash' > sample_merging_R1.sh

cat lten_ltri_dedup_sample_list.txt | while read sample_ID
do
ls ${sample_ID}*R1*fastq.gz | sort | paste - - -d ' ' >> sample_merging_R1.sh
done

paste -d ' ' lten_ltri_dedup_sample_list_to_paste.txt sample_merging_R1.sh > sample_merging_R1_to_out.sh 

sed -i 's:^:sbatch merge_reads.sh :g' sample_merging_R1_to_out.sh
``` 

## Trimming

**Content:**
1. **adapters.fa:** file with adapter sequences downloaded from the BBMap GitHub (https://github.com/BioInfoTools/BBMap/blob/master/resources/adapters.fa) 
2. **job_bbduk_trimming.sh:** script to conduct adapter and quality trimming on raw Illumina short reads. Removed reads shorter than 50 bp after trimming (minl=50), and regions with average quality below 30 (minq=30). 
Usage: 

````
sbatch job_bbduk_trimming_rna.sh *R1_001.fastq.gz *R2_001.fastq.gz adapters.fa 50 30
````

**Input:** forward and reverse reads in *fastq.gz format, file listing the sequences of adapters.  
**Output:** trimmed reads matching the string *adapt.qc.trimm.fastq.gz

