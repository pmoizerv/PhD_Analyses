#############
#get percentage covered with mashmap
library(seqinr)

# in_ref="pro4_ref.fa"
# in_que="pro4_que.fa"  
# out_name="bla"

args <- commandArgs(TRUE)
in_ref=args[[1]]
in_que=args[[2]]
out_name=args[[3]]

ref=read.fasta(in_ref)
que=read.fasta(in_que)
ff=file(paste0(out_name,".fa"),"w")
for(i in 1:length(ref)) {
  cat(">",names(que)[i],"_",names(ref)[i],"\n",sep="",file=ff)
  gap=which(ref[[i]]=="-")
  if(length(gap)!=0) {
    cat(que[[i]][-gap],"\n",sep="",file=ff)
  } else {
    cat(que[[i]],"\n",sep="",file=ff)
  }
}
close(ff)

