## Whle genome alignment for plants

Here I use [AnchorWave](https://github.com/baoxingsong/AnchorWave) to align the plant genomes and subsequently extract the genomic positions by turning the alignment to a pseudo-vcf. I did that in pairs of closely related species to extract outgroup information from the whole genome alignment, instead of the usual mapping procedure. More specifically:

-   Step1: Prepare the anchor files using [minimap2](https://github.com/lh3/minimap2)

-   Step2: Run anchorwave, get whole genome alignments in maf format

-   Step3: Convert maf to gvcf ([GATK](https://gatk.broadinstitute.org/hc/en-us/articles/360035531812-GVCF-Genomic-Variant-Call-Format%5D-style))

Subsequently, I extracted the info, parsed it into [est-sfs](https://sourceforge.net/projects/est-usfs/), extracted the outgroup info and then put the ancestral info in my original vcf. [This](https://github.com/jessstapley/Set_ancestral_allele_vcf) page might be useful for setting ancestral allele info in your vcf.
