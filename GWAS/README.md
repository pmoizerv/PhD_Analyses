## GWAS
A bit on the procedure I followed. I tried a bunch of different things but this was where I iended up for our data (i.e. basically a big indel (propably not important since it is not genotyped) with certain dominance established (important because we assume a dominance of the minor allele)

- Performed on the filtered vcf

- I perform filters for missingness (--geno 0) and maf (--maf 0.05) on plink (not shown here).

- I prune for LD in 50kb windows to reduce the associated SNPs with 0.2 $r^2$ threshold. First I extract the snps with `plink --bfile nofilter_miss0_maf005 --indep-pairwise 50kb 1 0.2 --out nofilter_miss0_maf005_50kb_0.2 --allow-no-sex --allow-extra-chr --threads 2 --pheno phenotypes.phe`

- I assume a dominant model for the minor allele and perform corrections to reduce Type 1 errors. I run plink, e.g. `plink --bfile nofilter_miss0_maf005 --model dom fisher --adjust --extract nofilter_miss0_maf005_50kb_0.2.prune.in --out nofilter_miss0_maf005_50kb_0.2 --allow-no-sex --allow-extra-chr --threads 2 --pheno phenotypes.phe`

- Note: the two scripts below are meant as reference and are not to be used as is

- I modify a bit the output to fit in the genotype info in the adjusted pvalues output with modify_plink_gwas_output.sh

- I plot using plot_plink_gwas_output.R
