#############
#get percentage covred with mashmap
library(seqinr)

# in_ref="/proj/uppstore2018025/nobackup/Lino/mashlz/ref/Lt_pin_p0.fa"
# in_pre="/proj/uppstore2018025/nobackup/Lino/mashlz/Lt_pin_p0_VS_p1_p85/Lt_pin_p0_VS_p1_p85_"
# in_mash="/proj/uppstore2018025/nobackup/Lino/mashlz/Lt_pin_p0_VS_p1_p85.bed"
# nn=20
# out_name="bla2"
# r="000009F_0"

args <- commandArgs(TRUE)
in_ref=args[[1]]
in_pre=args[[2]]
in_mash=args[[3]]
nn=args[[4]] ##to remove
out_name=args[[5]]


ref_gen=read.table(paste0(in_ref,".fai"),sep="\t",stringsAsFactors = F)

#get the number of bp aligned with mashmap
for(i in 1:nrow(ref_gen)) {
  ref_gen[i,3]=as.numeric(system(paste0("awk -v sca=",ref_gen[i,1]," '{if($1 == sca){bla+=($3-$2)}} END {print bla}' ",in_mash), inter=T))
}

ref_gen=cbind(ref_gen,ref_gen[,5])
rownames(ref_gen)=ref_gen[,1]
ref_gen[,4]=ref_gen[,5]=ref_gen[,6]=0
rownames(ref_gen)=ref_gen[,1]
ref_gen=ref_gen[,-1]
colnames(ref_gen)=c("bp_tot","bp_mash","bp_nuc","bp_gap","bp_diff")

ref=read.fasta(in_ref)
ref_ori=ref

#create ref full with nnn
for(i in 1:length(ref)) {
  ref[[i]]=rep("n",length(ref[[i]]))
  #cat(i,"\n")
}


##read coo of nucmer/lastz alignment
i=1
tab2=cbind(read.table(paste0(in_pre,i,"_tab.txt"),stringsAsFactors = F),i)
for(i in 2:nn) {
  tab2=rbind(tab2,cbind(read.table(paste0(in_pre,i,"_tab.txt"),stringsAsFactors = F),i))
}

tab2=cbind(tab2, bp=tab2[,3]-tab2[,2])

#sort for each scaffold based on length of alignment and populate the nn fasta
for(r in rownames(ref_gen)) {
  tab=tab2[which(tab2[,1]==r),]
  tab=tab[order(tab[,"bp"],decreasing = F),]
  
  for(j in 1:nrow(tab)) {
    fas=read.fasta(paste0(in_pre,tab[j,"i"],".fa"))
    #fill table bp
    seli=tab[j,2]:tab[j,3]
    nome=paste0(tab[j,5],":",tab[j,6],"-",tab[j,7],"_",tab[j,1],":",tab[j,2],"-",tab[j,3])
    
    # if(length(seli)!=length(fas[[nome]])) {
    #   #cat(j,"\t")
    #   stop("Error length different", j)
    #   ##problem sometimes double fa entry 45967:3705521-3705939 not anmymore
    # }
    ##populate nnn fasta
    #ref[[r]][seli]=fas[[nome]] ##keep the info on gap
    ref[[r]][seli]=gsub("-","n",fas[[nome]]) ##convert - in n    
    cat(j,"\t")
  }
  cat(r," Done.\n")
}


write.fasta(ref,names=paste0(names(ref),"_out"),file=paste0(out_name,".fa"))

########
# #create file with divergent based
#Not needed anymore I fill after.
# #fill table bp
# for(i in 1:length(ref)) {
#   
#   sel=which(ref[[i]]!="n")
#   tab3=cbind(chr=rep(as.character(names(ref)[i]),length(sel)), pos1=sel-1, pos2=sel,ref=ref_ori[[i]][sel],que=ref[[i]][sel])
#   write.table(tab3,file=paste0(out_name,"_",names(ref)[i],"_div.bed"),quote=F, row.names = F, col.names = F,sep="\t")
#   rm(tab3)
#   cat(i," Done.\n")
#   
# }


for(i in 1:length(ref)) {
  se1=length(which(ref[[i]]=="n"))
  se2=length(which(ref[[i]]=="-"))
  se3=table(ref_ori[[i]][which(ref[[i]]!="n")]==ref[[i]][which(ref[[i]]!="n")])["FALSE"]
  ref_gen[as.character(names(ref)[i]),"bp_gap"]=se2
  ref_gen[as.character(names(ref)[i]),"bp_nuc"]=ref_gen[as.character(names(ref)[i]),"bp_tot"]-(se1-se2) #remove that one n and gap
  ref_gen[as.character(names(ref)[i]),"bp_diff"]=se3-se2
  #cat(i,"\n")
}


ref_gen=cbind(ref_gen,p_mash=ref_gen[,2]/ref_gen[,1],p_nuc=ref_gen[,3]/ref_gen[,1],div=ref_gen[,5]/ref_gen[,3])

write.table(ref_gen,file=paste0(out_name,"_bp.txt"),sep="\t")
