#!/bin/bash


email=$1

# Event information
evtid=`grep "Public ID" $email | awk '{print $3}'`

evtpos=`grep "region name:" $email | awk '{for (i=3;i<=NF-1;i++){printf("%s_", $i)}{printf("%s", $NF)}}'`
evtmag=`grep "preferred" $email | head -1 | awk '{print $2}'`
originline=`cat -n $email | grep "Origin:"  | awk '{print $1}'`
originline2=`echo $originline | awk '{print $1+15}'`
evtdate=( `sed -n ${originline},${originline2}p $email | grep "Date" | awk '{print $2}' | sed 's/-/ /g'`)
evttime=( `sed -n ${originline},${originline2}p $email | grep "Time" | awk '{print $2}' | sed 's/:/ /g'` )
evtdep=`sed -n ${originline},${originline2}p $email | grep "Depth" | awk '{print $2}'`
evtlat=`sed -n ${originline},${originline2}p $email | grep "Latitude" | awk '{print $2}'`
evtlon=`sed -n ${originline},${originline2}p $email | grep "Longitude" | awk '{print $2}'`
evtfilename=$evtid

echo $evtid $evtpos $evtmag ${evtdate[0]} ${evtdate[1]} ${evtdate[2]} ${evttime[0]}  ${evttime[1]} ${evttime[2]} $evtdep $evtlat $evtlon $evtfilename
