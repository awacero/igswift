#! /bin/bash
# DP 2022 263
set -x
#
export HOME=/home/igjica
export PATH=${PATH}:/usr/local/bin

if [ X"`basename $HOME`" = X"igjica" ] ; then
  export auto_mode="YES"
else
  export auto_mode="NO"
fi
# maintenance mode
while getopts "ma" op
do
  case $op in
    m ) export auto_mode="NO"
    ;;
    a ) export auto_mode="YES"
  esac
done

evtinfodir=$HOME/seis/cmt/auto_process/srcplot
CMTscriptdir=$HOME/seis/cmt/script.auto.devel
#maildir=$evtinfodir/GFZmails
maildir=$evtinfodir/eqmails

tmpfile=$evtinfodir/evtinfo.tmp
mailbody=$evtinfodir/evtinfo.body
listfile=$evtinfodir/evtlist.dat
latest=$evtinfodir/latest.dat
logfile=$evtinfodir/evtinfo.log

addressfile=$CMTscriptdir/param/address.sh
address_default="igjica@localhost"

#notify_mag_low_lim="4.5"
#CMT_mag_low_lim="4.5"
#notify_mag_low_lim="4.0"
#CMT_mag_low_lim="4.0"
# DP 2022 291
notify_mag_low_lim="2.5"
CMT_mag_low_lim="2.5"

Philippine=(110 135 25 25)
Indonesia=(90 145 -15 25)
Ecuador=(-83 -73 -6 4)
Colombia=(-84 -65 -6 14)

# Mail addresses to send notifications
address=""
source $addressfile

if [ X"$address" = X"" ] ; then
  address=$address_default
fi

#
#
if [ ! -d $maildir ] ; then mkdir -p $maildir ; fi

# Information from mail
cd $evtinfodir
cat > $tmpfile
subject=`grep "Subject" $tmpfile`

##
#
mailid=`grep "Subject" $tmpfile | awk '{print $2}'`

#if [ ${mailid} = "GEOFON" ]; then
#	eqparam=(`${evtinfodir}/gfzmail2eqparam.sh $tmpfile`)
if [ ${mailid} = "BMKG" ]; then
	eqparam=(`${evtinfodir}/bmkgmail2eqparam.sh $tmpfile`)
elif [ ${mailid} = "PHIVOLCS" ]; then
	eqparam=(`${evtinfodir}/pvmail2eqparam.sh $tmpfile`)
elif [ ${mailid} = "IGEPN" ]; then
	eqparam=(`${evtinfodir}/igmail2eqparam.sh $tmpfile`)
elif [ ${mailid} = "SGC" ]; then
#	eqparam=(`${evtinfodir}/sgcmail2eqparam.sh $tmpfile`)
	eqparam=(`${evtinfodir}/igmail2eqparam.sh $tmpfile`)
else
	echo "Not earthquake alert e-mail."
	exit
fi

# Event information
evtid=${eqparam[0]}
evtpos=${eqparam[1]}
evtmag=${eqparam[2]}
evtdate=(${eqparam[3]} ${eqparam[4]} ${eqparam[5]})
evttime=(${eqparam[6]} ${eqparam[7]} ${eqparam[8]})
evtdep=${eqparam[9]}
evtloc=(${eqparam[10]} ${eqparam[11]} $evtdep)
evtfilename=${eqparam[12]}

#echo $evtid $evtpos $evtmag $evtdate $evttime $evtdep $evtloc

##
# Select region to be analysed
#
#if [ ${mailid} = "SGC" ]; then
#	in_out=`echo ${evtloc[0]} ${evtloc[1]} | awk -v latmin=${Colombia[2]} -v# latmax=${Colombia[3]} -v lonmin=${Colombia[0]} -v lonmax=${Colombia[1]} '{lat=#$1;lon=$2;if(lat>=latmin && lat<=latmax && lon>=lonmin && lon<=lonmax){print "i#n"}else{print "out"}}'`
#        if [ ${in_out} = "in" ]; then
#	    sline=`awk '($0=="") {print NR}' $tmpfile | head -1`
#	    mailsubject=`echo $subject | gawk 'BEGIN{FS="Subject: "}{print $2}'`
#	    awk '(NR>'$sline') {print $0}' $tmpfile > $mailbody
#        fi
if [ ${mailid} = "IGEPN" ]; then
	in_out=`echo ${evtloc[0]} ${evtloc[1]} | awk -v latmin=${Ecuador[2]} -v latmax=${Ecuador[3]} -v lonmin=${Ecuador[0]} -v lonmax=${Ecuador[1]} '{lat=$1;lon=$2;if(lat>=latmin && lat<=latmax && lon>=lonmin && lon<=lonmax){print "in"}else{print "out"}}'`
        if [ ${in_out} = "in" ]; then
	    sline=`awk '($0=="") {print NR}' $tmpfile | head -1`
	    mailsubject=`echo $subject | gawk 'BEGIN{FS="Subject: "}{print $2}'`
	    awk '(NR>'$sline') {print $0}' $tmpfile > $mailbody
        fi
#elif [ ${mailid} = "BMKG" ]; then
#	in_out1=`echo ${evtloc[0]} ${evtloc[1]} | awk -v latmin=${Philippine[2]}# -v latmax=${Philippine[3]} -v lonmin=${Philippine[0]} -v lonmax=${Philippine[1]} '{lat=$1;lon=$2;if(lat>=latmin && lat<=latmax && lon>=lonmin && lon<=lonmax){print "out"}else{print "in"}}'`
#	in_out2=`echo ${evtloc[0]} ${evtloc[1]} | awk -v latmin=${Indonesia[2]} -v latmax=${Indonesia[3]} -v lonmin=${Indonesia[0]} -v lonmax=${Indonesia[1]} '{lat=$1;lon=$2;if(lat>=latmin && lat<=latmax && lon>=lonmin && lon<=lonmax){print "in"}else{print "out"}}'`
#	if [ $in_out1 = "in" ] && [ $in_out2 = "in" ]; then
#		in_out="in"
#
#  		sline=`awk '($0=="") {print NR}' $tmpfile | head -1`
#		mailsubject=`echo $subject | gawk 'BEGIN{FS="Subject: "}{print $2}'`
#		awk '(NR>'$sline') {print $0}' $tmpfile > $mailbody
#	else
#		in_out="out"
#	fi
fi

echo $in_out

#
##

# Judge for sending annotation mail and running CMT inversion
big=`echo $evtmag | awk -v lim=$notify_mag_low_lim '{if($1>=lim){printf("YES")}else{printf("NO")}}'`
analysis=`echo $evtmag | awk -v lim=$CMT_mag_low_lim '{if($1>=lim){printf("YES")}else{printf("NO")}}'`

if [ X"$in_out" = X"in" ] ; then
# Store event information (recieved mail) to a file
  i="1"
  outfile=$maildir/${evtfilename}_$i
  while [ -f $outfile ] ; do
    i=$((i+1))
    existfile=$outfile
    outfile=$maildir/${evtfilename}_$i
  done
  if [ X"$existfile" != X"" ] ; then
    if [ X"`diff $tmpfile $existfile`" != X  ] ; then
      mv $tmpfile $outfile
    fi
  else
    mv $tmpfile $outfile
  fi

# Output event list to $listfile and latest event to $latest
  grep -v $evtid $listfile > $tmpfile
  mv $tmpfile $listfile
  echo ${evtdate[*]} ${evttime[*]} ${evtloc[*]} $evtmag $evtid $evtpos >> $listfile
  sort $listfile | uniq | tail -1 > $latest

# Plot epicenter map
#  $evtinfodir/srcplt.sh &

# Notification by mail
  if [ X"$auto_mode" = X"YES" ] ; then
    subject="M${evtmag}_${evtloc[2]}km_$evtpos"
    if [ X"$big" = X"YES" ] ; then
      for to in $address ; do
        cat $mailbody | mail -s $subject $to &
#        cat $mailbody > /dev/null
      done
    fi
  fi
# CMT inversion
  if [ X"$analysis" = X"YES" ] ; then
    source $CMTscriptdir/envset.sh

    #$CMTscriptdir/auto_process_swift2fixloc_paral.sh ${evtdate[*]} ${evttime[*]} ${evtloc[*]} $evtmag $evtid $evtpos
   
    # DP 2022 263
    $CMTscriptdir/auto_process_swift2fixloc_paral.sh ${evtdate[*]} ${evttime[*]} ${evtloc[*]} $evtmag $evtid $evtpos 2>&1 | tee /home/igjica/tmp_dpacheco/logs/auto_process_swift2fixloc_paral.sh.log.`date -u +%Y%j.%H%M` 
  fi
fi

#rm $tmpfile
\rm $mailbody
