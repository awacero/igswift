#! /bin/sh
tmpfile=evtinfo.tmp
listfile=evtlist.dat
latest=latest.dat

sort $listfile | uniq > $tmpfile
mv $listfile ${listfile}.old
mv $tmpfile $listfile
sort $listfile | uniq | tail -1 > $latest

