## Variant calling and filtering

This folder contains scripts used for variant calling and filtering. 

**Content:**

1. **create_windows_vc.sh:** script used to create genome windows of 1 Mb to run variant calling jobs over them so that the analyses are optimized. 

```
sbatch create_windows_vc.sh reference_genome.fa.fai 1000000
```

**Input:** index (*fai) file from reference genome.

**Output:** *bp.win files listing windows for variant calling analyses. 

2. **variant_calling_bcftools.sh:** script used to call genetic variants with mpileup from BCFTools. Variants were called per windows to optimize the process. Usage, e.g.:

```
cat LG10.500000bp.win | while read WIN
do sbatch variant_calling_bcftools.sh reference_genome.fa list_bam_files.txt ${WIN} output_suffix
done
```

**Input:** see description in script. 

**Output:** *bcf.vcf files per window. 

3. **concat_n_summary_vcf.sh:** concatenates vcf files obtained per window with variant_calling_bcftools.sh. 

```
sbatch concat_n_summary_vcf.sh string_common_vcf_files
```

**Input:** vcf files that resulted from conducting variant calling per window. 

**Output:** concatenated vcf file compressed and indexed (*vcf.gz, *vcf.gz.tbi) and summary statistics of variants called per sample (*sample_stats.out)


4. **get_snp_inv_vcf.sh:** retains only balletic SNPs and invariant sites from an uncompressed vcf file. 

```
sbatch get_snp_inv_vcf.sh concatenated.vcf
```

**Input:** uncompressed vcf file that resulted from concatenated windows. 

**Output:** biallelic_snp.inv.vcf, biallelic_snp.inv.vcf.gz and biallelic_snp.inv.vcf.gz.tbi. 

5. **filter_vcf_bcftools.sh:** filters vcf files containg only biallelic SNPs and invariant sites using bcftools. Usage: 

```
sbatch filter_vcf.sh biallelic_snp.inv.vcf filter_code_ID min_quality min_mapped_depth min_mapped_depth min_miss_data
```

**Input:** uncompressed vcf file gathering biallelic SNPs and invariant sites.

**Output:** filtered vcf file gathering biallelic SNPs and invariant sites.

