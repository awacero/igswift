#!/usr/local/bin/perl


#
#use strict;
use CGI;

my $cgi = new CGI;


#
my $rootdir, $datadir;
my @dirs;

$rootdir = `pwd`;

#
print $cgi->start_html(-title=>'List of source locations and mechanisms obtained from waveform inversions (Indonesia region) by NIED, Japan');
print "<center>\n";
print "<p align=\"right\">\n";
print "<small>\n";
print $cgi->a({href=>"http://www.isn.bosai.go.jp/en/index.html"}, "International seismic nentwork, NIED, Japan") ."\n";
print "</small>\n";
print "</p>\n";
print "<p>\n";
print "List of source locations and mechanisms obtained from waveform inversions (Indonesia region).\n";
print "</p>\n";
print "<table cellpadding=\"10\" cellspacing=\"0\" border=\"1\">\n";
print "<thead>\n";
print "<tr bgcolor=\"#ffccff\">\n";
print "<th>Date (UTC)</th>\n";
print "<th>Longitude</th>\n";
print "<th>Latitude</th>\n";
print "<th>Depth (km)</th>\n";
print "<th>Mw</th>\n";
print "<th>Location</th>\n";
print "<th>Analysis</th>\n";
print "</tr>\n";
print "</thead>\n";
print "<tbody>\n";


#
@dirs = reverse(glob("[12]*[0-9]"));
foreach $datadir (@dirs) {
#	print "$datadir\n";
	if (-d $datadir) {
		chdir($datadir);
		&dirproc($datadir);
		chdir("..");
	}
}

#
print "</tbody>\n";
print "</table>\n";
print "</center>\n";
print $cgi->end_html;



#
sub dirproc {
	my($datadir) = @_;
	my $file, $version, $status, $htmlfile, $year, $month, $day, $hour, $minute, $second, $evlon, $evlat, $evdep, $mw, $analysis, $location, $update, $date, $htmlpath;
	my @files;

	if (-e "source.prm") {
		open (SF, "source.prm");
	} else {
		return;
	}
	while (<SF>) {
		chomp;
		if (/^\s*(\w+)\s*\=\s*(.+)/) {
			if ($1 eq "status") { 
				$status = $2;
#				print "Status = $status\n";
			}
			if ($1 eq "htmlfile") { 
				$htmlfile = $2;
#				print "HTMLfile = $htmlfile\n";
			}
			if ($1 eq "year") {
				$year = $2;
#				print "Year = $year\n";
			}
			if ($1 eq "month") {
				$month = $2;
#				print "Month = $month\n";
			}
			if ($1 eq "date") {
				$day = $2;
#				print "Day = $day\n";
			}
			if ($1 eq "hour") {
				$hour = $2;
#				print "Hour = $hour\n";
			}
			if ($1 eq "minute") {
				$minute = $2;
#				print "Minute = $minute\n";
			}
			if ($1 eq "second") {
				$second = $2;
#				print "Second = $second\n";
			}
			if ($1 eq "evlon") {
				$evlon = $2;
				$evlon =~ /(\d+\.\d+)\s([EW])/;
				$evlon = "$1&#176;$2";
#				print "Longitude = $evlon\n";
			}
			if ($1 eq "evlat") {
				$evlat = $2;
				$evlat =~ /(\d+\.\d+)\s([NS])/;
				$evlat = "$1&#176;$2";
#				print "Latitude = $evlat\n";
			}
			if ($1 eq "evdep") {
				$evdep = $2;
#				print "Depth = $evdep\n";
			}
			if ($1 eq "mw") {
				$mw = $2;
#				print "Mw = $mw\n";
			}
			if ($1 eq "analysis") {
				$analysis = $2;
#				print "Analysis = $analysis\n";
			}
			if ($1 eq "location") {
				$location = $2;
				$location =~ tr/_/ /;
#				print "Location = $location\n";
			}
		}
	}
	close (SF);

	if ($status eq "OK") { 
#		print "=== OK ===\n";
		$date = "$year-$month-$day $hour:$minute";
		$htmlpath = "$datadir/$htmlfile";
		print "<tr>\n";
		print "<td><a href=\"$htmlpath\">$date</a></td>\n";
		print "<td align=\"center\">$evlon</td><td align=\"center\">$evlat</td><td align=\"center\">$evdep</td>\n";
		print "<td align=\"center\">$mw</td>\n";
		print "<td>$location</td>\n";
		print "<td>$analysis</td>\n";
		print "</tr>\n";
	}
}
