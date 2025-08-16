##############
#Renameing the scaffold of L. trigynum and split scaf_8

#/proj/uppstore2019057/nobackup/Ltenue_genome/04_results/Lino_MF/L_tri

library(seqinr)
fas=read.fasta("L_trigy.fa") 

fas=list(fas[[1]],fas[[2]],fas[[3]],fas[[4]],fas[[5]],fas[[6]],fas[[7]],fas[[8]],fas[[9]],NULL,
         fas[[10]],fas[[11]],fas[[12]],fas[[13]],NULL)

fas[[15]]=fas[[8]][55663832:56071273]
fas[[10]]=fas[[8]][56071274:126084720]
fas[[8]]=fas[[8]][1:55663831]

nomi_new=paste0("scaf_",1:15)

write.fasta(fas,names=nomi_new,
            file="L_trigynum_new.fa")
