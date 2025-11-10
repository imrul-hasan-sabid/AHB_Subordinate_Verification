rm -rf INCA_libs
source /tools/script/bashrc_ius15
source /tools/script/src_adv_analog

irun -f filelist.f -access +rwc -uvm +UVM_TESTNAME=$1 +UVM_VERBOSITY=$2 $3

