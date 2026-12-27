load TEST -silent
box values 0 0 20um 20um
paint metal1
label m1 center metal1
box values 1um 1um 19um 19um
paint metal2
label m2 center metal2
select top cell
drc style drc(full)
drc on
drc check
drc catchup
drc count total
extract do local
extract all
ext2spice lvs
ext2spice cthresh 0
ext2spice subcircuit top on
ext2spice -o parasitic.spice
quit -noprompt
