#!/bin/awk -f
BEGIN{
	OFS="\t";
}
NR<=pos_h {
	print $0;
	next;
}

{
	if($5=="." || $5=="*") { #inv or false inv anyway should be removed before
		print $0;
	} else {	#snp
			flag=0;
		split($9,format,":");
		i=1;
		flag2="NO";
		for (azz in format) {
			#print azz;
			if(format[azz]=="AD") {
				j=i;
				flag2="SI";
			}
			i++;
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
			} else { #check each individual
				if(substr($i,1,3) == "0/1") {
					split($i,bla,":");
			  		split(bla[j],AD,",");
			  		#print $i;
			  		#print AD[1],AD[2];
			  		somma=AD[1]+AD[2];
			  		if(somma==0) {
			  			flag++;
			  		} else {
			  			AB=AD[1]/somma;
			  			if( AB<minAB ) {
			    			flag++
			  			}
			  			if( AB>maxAB ) {
			    			flag++
			  			}
			  		}
				}
			}
		}

		if(flag<=max_miss) {
			#print $1,$2,$2;
			#print $0;
			for(i=1; i<=9; i++) {
				printf $i"\t";
			}

			for(z=10; z<n_ind; z++) {

				if(substr($z,1,3) == "0/1") {
					split($z,bla,":");
			  		split(bla[j],AD,",");
			  		#print "secondo";
			  		#print $z;
			  		#print AD[1],AD[2];
			  		#print "ciao";

			  		somma=AD[1]+AD[2];
			  		if(somma==0) {
			  			printf "./.\t";
			  		} else {
			  			AB=AD[1]/somma;
			  			if( AB<minAB || AB>maxAB ) {
			    			printf "./.\t";
			  			} else {
			  				printf "%s",$z"\t";
			  			}
			  		}
				} else {
			  		printf "%s",$z"\t";
			  	}		
			}
			#for the problem of the last tab do the last one
			#z++; #keep out you add before at line 59
			if(substr($z,1,3) == "0/1") {
				split($z,bla,":");
				split(bla[j],AD,",");
			  	somma=AD[1]+AD[2];
			  	if(somma==0) {
			  		printf "./.";
			  	} else {
			  		AB=AD[1]/somma;
			  		if( AB<minAB || AB>maxAB ) {
			    		printf "./.";
			  		} else {
			  			printf "%s",$z;
			  		}
			  	}
			} else {
				printf "%s",$z;
			}		

			print "";
		}
	}

}
