#!/bin/awk -f
BEGIN{
	OFS="\t";
}
NR<=pos_h {
	print $0;
	next;
}

{
	flag=0;
	#print flag, $1,$2,$9;
	split($9,format,":");
	flag2="NO";
	#i=1;

	for (azz in format) {
		#print azz;
		if(format[azz]=="DP") {
			#j=i;
			j=azz;
			flag2="SI";
		}
		#i++;
	}
	if(flag2=="NO") {
		print "Error in format:";
		print $0;
        exit 1
	}

	#print j;

	for(i=10; i<=n_ind; i++) {
		if(substr($i,1,3) == "./.") {
			flag++;
		} else { #check DP

		  split($i,bla,":");

		  if(bla[j]<minDP) {
		    flag++
		  }
		  if(bla[j]>maxDP) {
		    flag++
		  }
		}
		#print bla[j],j,"ciao",flag;
	}

	#print "entro",max_miss,flag,$20;

	if(flag<=max_miss) {
		#print $1,$2,$2;
		#print $0;
		for(i=1; i<=9; i++) {
			printf $i"\t";
		}

		for(z=10; z<n_ind; z++) {
			split($z,bla,":");
			#print z,"_bla_",$z;

			if(bla[j]<minDP || bla[j]>maxDP ) {
		    	printf "./.\t";
		  	} else {
		  		printf "%s",$z"\t";
		  	}
		}
		#for the problem of the last tab do the last one
		#z++; #keep out you add before at line 48
		split($z,bla,":");
		#print z,"_bla_",$z;
		if(bla[j]<minDP || bla[j]>maxDP ) {
			printf "./.";
		} else {
		  	printf "%s",$z;
		}
		print "";
	}
	


}
