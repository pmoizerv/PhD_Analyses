#!/usr/bin/Rscript

options(warning.length=5000)

require("getopt")

args <- commandArgs(TRUE)
wd <- getwd()

spec = matrix(c(
  "Input"                         ,  "I"  , 1, "character", 
  "no_cores"                      ,  "c"  , 1, "numeric",
  "project"                       ,  "p"  , 2, "character"
)
, byrow = TRUE, ncol = 4)

opt = getopt(spec)

# Get bootstrap number based on the amount of *pop.sofos.txt files, and reduce it by 2 (obs derived SFS and concatenated SFS files)
bootstrap=length(sort(list.files(pattern="sofos.txt$")))-2
target_bed_f=gsub("[.].*$", "", opt$Input)
path_git_folder_genomic_DFE="/proj/snic2020-2-27/nobackup/Ltenue_Ltrigynum_genome/04_results/analyses_jgv/07_polym_selection/DFE"

DFE_jobname <- list()

    for(i in 1:5){
      DFE_jobname[[i]] <-	sprintf("DFE_bootstraped_%s_%s_rep%s.sh", bootstrap, target_bed_f, i)
      
      cat(sprintf("#!/bin/bash\n#SBATCH -A %s\n#SBATCH -p core\n#SBATCH -n 2\n#SBATCH -t 6:00:00\n#SBATCH -J DFE-alpha_rep%s\nmodule load bioinfo-tools R_packages\n",
                  opt$project,
                  i),
          file = DFE_jobname[[i]], fill = T)

      cat(sprintf("Rscript %s/dfe_alpha_for_R.R -I %s -f 1 -e 2 -P 0 -J 1 -c %s -x 0 -r ./DFE_%s_2epoch_%s_rep%s\n" , path_git_folder_genomic_DFE, opt$Input , opt$no_cores, bootstrap, target_bed_f, i), file = DFE_jobname[[i]], fill = T, append = T)
      cat(sprintf("Rscript %s/dfe_alpha_for_R.R -I %s -f 1 -e 1 -P 0 -J 1 -c %s -x 0 -r ./DFE_%s_1epoch_%s_rep%s\n" , path_git_folder_genomic_DFE, opt$Input , opt$no_cores, bootstrap, target_bed_f, i), file = DFE_jobname[[i]], fill = T, append = T)
      
    }
