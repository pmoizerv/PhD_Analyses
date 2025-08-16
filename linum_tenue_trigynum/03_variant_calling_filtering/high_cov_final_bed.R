#!/usr/bin/Rscript



require("tidyverse")
require("data.table")

args=commandArgs(TRUE)
options(warn=-1, warning.length=2000, scipen = 999)
wd=getwd()
cat(paste("cd", wd, "\n"), fill=T)

#args[[1]] <-"popgeno_all_pop.regions_high_cov_2x_80_sig.bed"

win_all_pops=args[[1]]

win_all_pops_file=fread(win_all_pops, col.names = c("chr", "start", "end"))

win_all_pops_file=win_all_pops_file %>% distinct() %>% # %>% arrange_all()
  group_by(chr) %>%
  arrange(chr, as.numeric(start), as.numeric(end), .by_group = TRUE)

out_file=paste(gsub(".bed", "", win_all_pops), "all_pops.bed", sep="_")

write.table(win_all_pops_file, file=out_file, col.names = F, row.names = F, quote = F, sep = "\t") 

