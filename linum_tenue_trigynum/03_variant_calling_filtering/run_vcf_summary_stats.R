#!/usr/bin/Rscript

# This script is used to run the vcf_summary_stats.Rmd RMarkdown script to produce an html report summarising several site and individual-based statistics. 
# Summary files (pi.txt, frq, idepth, imiss, ldepth.mean, lmiss, lqual, het) and vcf_summary_stats.Rmd should be in the same folder where the analyses is being run. 

# Usage:
# Rscript run_vcf_summary_stats.R output_file output_dir

# Arguments:

# output_file= name given to output html file
# output_dir= define folder to print output

library("rmarkdown")

args=commandArgs(TRUE)
options(warn=-1, warning.length=2000, scipen = 999)
wd=getwd()
cat(paste("cd", wd, "\n"), fill=T)

# Define arguments
output_file=args[[1]]
output_dir=args[[2]]

# Render report using specifications in vcf_summary_stats.Rmd
render("vcf_summary_stats.Rmd", "html_document", output_file=output_file, output_dir=output_dir)
