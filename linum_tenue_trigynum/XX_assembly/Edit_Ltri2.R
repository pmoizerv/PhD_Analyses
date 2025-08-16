##############
#Renameing the scaffold of L. trigynum and split scaf_8

#/proj/uppstore2019057/nobackup/Ltenue_genome/04_results/Lino_MF/L_tri

library(seqinr)
fas=read.fasta("/crex/proj/uppstore2019057/private/Linum_ref/L_trigynum_pilon2.fasta") 

fas2=list()

fas2[[1]]=rev(comp(fas[[1]]))
fas2[[1]][which(is.na(fas2[[1]]))]="n"
fas2[[2]]=fas[[6]]
fas2[[3]]=rev(comp(fas[[8]]))
fas2[[3]][which(is.na(fas2[[3]]))]="n"
fas2[[4]]=fas[[3]]
fas2[[5]]=fas[[2]]
fas2[[6]]=rev(comp(fas[[10]]))
fas2[[6]][which(is.na(fas2[[6]]))]="n"
fas2[[7]]=fas[[5]]
fas2[[8]]=c(rev(comp(fas[[9]][1:22968678])),rep("n",100),rev(comp(fas[[9]][(22968678+1):length(fas[[9]])])))
fas2[[8]][which(is.na(fas2[[8]]))]="n"
fas2[[9]]=fas[[4]]
fas2[[10]]=rev(comp(fas[[7]]))
fas2[[10]][which(is.na(fas2[[10]]))]="n"
fas2[[11]]=fas[[11]]
fas2[[12]]=fas[[12]]
fas2[[13]]=fas[[13]]
fas2[[14]]=fas[[14]]
fas2[[15]]=fas[[15]]

nomi_new=paste0("chr_",1:15)

write.fasta(fas2,names=nomi_new,
            file="/crex/proj/uppstore2019057/private/Ltrigynum_genome/02_ref_genome/L_trigynum_v1.fasta",nbchar=60)


####################
# rev(comp(seq))
# 
# library(pafr)
# 
# ali4 <- read_paf("/Users/fraca/Downloads/Ltri_scaf9_VS_Lten_LG8.paf")
# ali4 <- read_paf("/Users/fraca/Downloads/Ltri_chr8_VS_Lten_LG8.paf")
# ali4 <- read_paf("/Users/fraca/Downloads/Ltri_chr1_VS_Lten_LG1.paf")
# ali4 <- read_paf("/Users/fraca/Downloads/Ltri_scaf1_VS_Lten_LG1.paf")
# ali4 <- read_paf("/Users/fraca/Downloads/Ltri_scaf1_rc_VS_Lten_LG1.paf")
# dotplot(ali4,xlab = "",ylab ="" ,label_seqs = T)
