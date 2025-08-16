## Coverage and TE analyses scripts

As I ran these two generally in parallel due to using updated annotation/assemblies, I put them here together.  
Also, they are not really polished, more like descriptive "how to"s that include scripts.

---
### Coverage

Scripts used for the [S-locus paper](https://doi.org/10.1111/nph.70392)

---
### TE

I used [HiTE](https://github.com/CSU-KangHu/HiTE).  
The following applies to version 3.2. It has been updated since then and LTR_retriever has been changed for a native program. However, when I tried to run the newer version, there was an issue with defining temporary folder and I couldn't run on dardel. They have said it will be fixed, so you might want to update the following guide.
Also, the conda env had issues. So I used singularity. Note, it might need a lot of resources:

```
singularity pull HiTE.sif docker://kanghu/hite:3.2 # only once
# And then submit a job on dardel:
#!/bin/bash
#SBATCH -A project_id
#SBATCH -J hite
#SBATCH -t 1-00:00:00
#SBATCH -p main
#SBATCH --nodes=1
#SBATCH --mem=440GB

ml PDC
ml singularity
# ${1}: assembly OBS! it has to be a normal file, not a softlink
singularity run -B /project/dir/nobackup/testrun_pana/:/project/dir/nobackup/testrun_pana/ --pwd /HiTE /project/dir/nobackup/testrun_pana/HiTE/HiTE.sif python main.py --genome /project/dir/nobackup/testrun_pana/HiTE/${1}  --outdir /project/dir/nobackup/testrun_pana/HiTE/${1}_HiTE/ --plant 1 --annotate 1 --intact_anno 1 --recover 1 --miu 1.3e-08 --thread 256
```

Note: I think it is better to run RepeatMasker in sensitive mode using the output TE libraries. For example:
`RepeatMasker -lib confident_TE.cons.fa -xsmall -s -pa 4 -gff < my_assembly.fa >`
