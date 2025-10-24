#!/bin/bash

email=$1
eqreport=`grep -n "Preliminary Earthquake Report" $email | tr : \  | awk '{print $1}'`

# Event information
evtid=`grep "Event-ID" $email | awk '{print $2}'`

evtpos=`tail +$eqreport $email | head | grep "Region" | awk '{for (i=2;i<=NF-1;i++){printf("%s_", $i)}{printf("%s", $NF)}}'`
evtmag=`tail +$eqreport $email | head | grep "Magnitude" | awk '{print $2}'`
evtdate=( `tail +$eqreport $email | head | grep "Time" | awk '{print $2}' | tr /- \  ` )
evttime=( `tail +$eqreport $email | head | grep "Time" | awk '{print $3}' | tr : \  ` )
evtdep=`tail +$eqreport $email | head | grep "Depth" | awk '{print $2}'`
evtlat=`tail +$eqreport $email | head | grep "Epicenter" | awk '{lat=$2;NS=$3;if(NS=="S"||NS=="s"){lat=-lat};print lat}'`
evtlon=`tail +$eqreport $email | head | grep "Epicenter" | awk '{lon=$4;EW=$5;if(EW=="W"||EW=="w"){lon=-lon};print lon}'`
#evtloc=( `tail +$eqreport $email | head | grep "Epicenter" | awk '{lat=$2;NS=$3;lon=$4;EW=$5;if(NS=="S"||NS=="s"){lat=-lat};if(EW=="W"||EW=="w"){lon=-lon};print lat, lon}'` $evtdep )
evtfilename=$evtid

echo $evtid $evtpos $evtmag ${evtdate[0]} ${evtdate[1]} ${evtdate[2]} ${evttime[0]}  ${evttime[1]} ${evttime[2]} $evtdep $evtlat $evtlon $evtfilename
