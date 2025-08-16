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
		print $0; ##da rimettere
	} else {	#snp
		flag=0;
		split($9,format,":");
		flag2="NO";
		#print j,"ciao1_pri";
		for (azz in format) {
			if(format[azz]=="DP4") {
				j=azz;

				flag2="SI";
			}
			#print i,j,azz,format[azz],flag2,"ciao1";
		}
		if(flag2=="NO") {
			print "Error in format:";
			print $0;
    	    exit 1
		}
		#print j,"ciao1_dopo";

		for(i=10; i<=n_ind; i++) {
			if(substr($i,1,3) == "./.") {
				flag++;
			} else { #check DP4
				if(substr($i,1,3) == "0/1") {
					split($i,bla,":");
			  		split(bla[j],DP4,",");
			  		somma=DP4[1]+DP4[2]+DP4[3]+DP4[4];
			  		if(somma==0) {
			  			flag++;
			  		} else {
			  			AB=(DP4[1]+DP4[2])/somma;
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
		#print $1,$2,j," ciaot ",flag;
		if(flag<=max_miss) {
			for(i=1; i<=9; i++) {
				printf $i"\t";
			}

			for(z=10; z<n_ind; z++) {

				if(substr($z,1,3) == "0/1") {
					split($z,bla,":");
			  		split(bla[j],DP4,",");

			  		somma=DP4[1]+DP4[2]+DP4[3]+DP4[4];
			  		#printf somma"zio_"j"_"z"_";

			  		if(somma==0) {
			  			printf "./.\t";
			  		} else {
			  			AB=(DP4[1]+DP4[2])/somma;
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
			#z++; #keep out you DP4d before at line 59
			if(substr($z,1,3) == "0/1") {
				split($z,bla,":");
				split(bla[j],DP4,",");
			  	somma=DP4[1]+DP4[2]+DP4[3]+DP4[4];
			  	if(somma==0) {
			  		printf "./.";
			  	} else {
			  		AB=(DP4[1]+DP4[2])/somma;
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
