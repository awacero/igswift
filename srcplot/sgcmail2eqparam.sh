#!/bin/bash


email=$1

# Event information
evtid=`grep "BOLETIN" $email | head -n 1 | awk '{print $6}'`

evtpos=`grep "REGION:" $email | head -n 1 | awk '{for (i=2;i<=NF-1;i++){printf("%s_", $i)}{printf("%s", $NF)}}'`
evtmag=`grep "MAGNITUD:" $email | head -1 | awk '{print $2}'`
evtdate=`grep "FECHA:" $email | head -n 1 | awk '{print $2}' | sed 's/-/ /g'`
evttime=`grep "FECHA:" $email | head -n 1 | awk '{print $3}' | sed 's/:/ /g'`
evtdep=`grep "PROFUNDIDAD:" $email | head -n 1 | awk '{print $2}'`
evtlat=`grep "LATITUD:" $email | head -n 1 | awk '{print $2}'`
evtlon=`grep "LONGITUD:" $email | head -n 1 | awk '{print $2}'`
evtfilename=$evtid

echo $evtid $evtpos $evtmag ${evtdate[0]} ${evtdate[1]} ${evtdate[2]} ${evttime[0]}  ${evttime[1]} ${evttime[2]} $evtdep $evtlat $evtlon $evtfilename
