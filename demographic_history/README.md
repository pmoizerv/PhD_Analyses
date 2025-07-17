## dadi scripts

### dadi_1D

Has the files needed to run dadi on one population. You need the SFS alrady produced using easySFS (or any other way you like)

### dadi_2D
Has the files needed to run dadi for joint inference in two populations. YOu need the (SFSs)

### bootstrap
I should incorporate the bootstrap procedure in each inference. The problem is that I don't always subsample and if I do, I need to somehow specify that. Also the differences between running 1D and 2D (see below)  
You need more files (vcf, indipop, sfs)

### Differences

You might easily notice that there is a difference in logic in running 1D and 2D pipelines. That is because of the different times needed to run them.  
Specifically, 2D models take much longer. Moreover, in my occasion I usually wanted to test a relativelly small number of populations (SFSs) but a lot more models in 2D. So I think it makes more sense to run it like that. Maybe not, I will need to think about changing one of them if needed.  
Another reason, is historical. I started running 1D and 2D models at different times in my PhD and was unused to each other :)
