#! /bin/bash
listfile=evtlist.dat
latest=latest.dat

if [ $# -ne 1 ] ; then
  echo Usage: `basename $0` [event ID]
  exit
fi

id=$1

focused=${id}.dat
if ! ( grep $id $listfile > $focused ) ; then
  echo Event id $id does not found in $listfile
  exit
fi

outfile="srcplt.${id}.ps"
jpgfile="srcplt.${id}.jpg"
cptfile="depth.cpt"
convertopts="-rotate 90 -trim"

export GMTHOME=/usr/local/GMT
export PATH=${PATH}:${GMTHOME}/bin

ipage="-K"
mpage="-K -O"
fpage="-O"

# Plotting basemap
XL="24"

rm .gmt*
gmtset BASEMAP_TYPE plain
gmtset ANOT_FONT_SIZE 10
gmtset LABEL_FONT_SIZE 14
#gmtset DEGREE_FORMAT 3
gmtset PLOT_DEGREE_FORMAT +DF

lonmin=90
lonmax=145
latmin=-15
latmax=10
proj=-JM${XL}
range=-R${lonmin}/${lonmax}/${latmin}/${latmax}
textproj=-JX10
textrange=-R0/10/0/10
bpen="1/64/64/64"

psbasemap $proj $range -Ba5 -X3 -Y7 $ipage > $outfile
pscoast -R $proj -Dh -N1/$bpen -W$bpen -G224/255/208 -S240/255/255 $mpage >> $outfile

if [ ! -f $cptfile ] ; then
  makecpt -Crainbow -I -T0/700/10 > $cptfile
fi
psscale -C$cptfile -D20/-2.5/8/0.5h -Ba100f50:Depth: $mpage >> $outfile

# focused event
epcpen="-SA -W2"
awk '{print $8, $7, $9, 4^($10/4-1.5)/2}' $focused | psxy $range $proj $epcpen -C$cptfile $mpage >> $outfile

# epicenter distribution
epcpen="-Sc -W2"
awk '{print $8, $7, $9, 4^($10/4-1.5)/3}' $listfile | psxy $range $proj $epcpen -C$cptfile $mpage >> $outfile

#awk '{lon=$8;lat=$7;if(lon>120){pltlon=132.5;pltlat=5;jst="L"}else{pltlon=101.5;pltlat=-8;jst="R"};if(lat>=0){ns="N"}else{ns="S";lat=-lat};printf("%f %f 10 0 1 %sM %s/%s/%s %s:%s:%s (UTC)\n%f %f 10 0 1 %sM M %s: %s %s, %s E, %s km",pltlon,pltlat+0.4,jst,$1,$2,$3,$4,$5,$6, pltlon,pltlat-0.4,jst,$10,lat,ns,lon,$9)}' $focused | pstext $range $proj $mpage >> $outfile
#awk '{lon=$8;lat=$7;if(lon>120){pltlon=132.5;pltlat=5}else{pltlon=101.5;pltlat=-8};printf("%s %s\n%s %s",lon,lat,pltlon,pltlat)}' $focused | psxy $range $proj $mpage >> $outfile
pstext <<EOF $range $proj $mpage >> $outfile
130.5 9 10 0 0 LM Hypocenters determined by GEOFON
EOF

#
psbasemap $proj $range -Lf97.5/-12/0/1000k $mpage >> $outfile

#
awk '{print $1, $2, 4^($3/4-1.5)/3}' <<EOF | psxy $textrange $textproj -Y-5 -Sc -W2 $mpage >> $outfile
1 2.5 4
2 2.5 5
3 2.5 6
4 2.5 7
5 2.5 8
EOF

awk '{print $1, $2, 4^($3/4-1.5)/3}' <<EOF | psxy $textrange $textproj -SA -W2 $mpage >> $outfile
7 2.2 7
EOF

pstext <<EOF $textrange $textproj $mpage >> $outfile
1 1.7 12 0 1 CM 4
2 1.7 12 0 1 CM 5
3 1.7 12 0 1 CM 6
4 1.7 12 0 1 CM 7
5 1.7 12 0 1 CM 8
3 1.0 12 0 1 CM Magnitudes
#7 1.7 12 0 1 CM Focused
EOF

awk '{lon=$8;lat=$7;if(lat>=0){ns="N"}else{ns="S";lat=-lat};printf("%f %f 12 0 0 LM %s/%s/%s %s:%s:%s (UTC) M %s\n%f %f 12 0 0 LM %s %s, %s E, %s km",1,2.5,$1,$2,$3,$4,$5,$6,$10, 1,1.9,lat,ns,lon,$9)}' $focused | pstext $textrange $textproj -X7 $mpage >> $outfile

nevents=`cat $listfile | sort | uniq | wc -l`
oldestdate=`cat $listfile | sort | head -1 | awk '{printf("%s/%s/%s",$1,$2,$3)}'`
focuseddate=`cat $latest | awk '{printf("%s/%s/%s",$1,$2,$3)}'`
pstext <<EOF $textrange $textproj -X10 $fpage >> $outfile
3.0 3.5 12 0 0 CM $nevents earthquakes on this map
3.0 3.0 12 0 0 CM $oldestdate - $focuseddate
EOF

convert $convertopts $outfile $jpgfile
scp $jpgfile $outfile sysop@localhost:/home/sysop/Public/events
