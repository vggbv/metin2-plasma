#!/bin/bash
# Programy, ktore zajmuja najwiecej RAM-u (suma procesow o tej samej nazwie): MiB<tab>nazwa
ps -eo rss=,comm= | awk '{r=$1; $1=""; sub(/^ /,""); s[$0]+=r} END {for (n in s) printf "%d\t%s\n", s[n]/1024, n}' | sort -rn | head -5
