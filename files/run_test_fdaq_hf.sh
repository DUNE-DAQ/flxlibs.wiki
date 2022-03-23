#!/bin/bash
set -e # exit if any command exits with non-zero status

TEST_LOG="test_fdaq_hf_result.log" # log file of test results

echo "RUNNING THE TEST WILL OVERWRITE EXSITING OUTPUT FILES, PLEASE ENSURE YOU RENAME/MOVE ANY OUTPUT FILES YOU WANT TO KEEP."
echo "test running in 5s..."
sleep 5

echo "Doing full reset:"
flx-reset ALL; flx-init; flx-reset GTH; flx-info LINK
echo "enabling readout link 0 and tp link 5:"
sleep 1
flx-config -d 0 set DECODING_LINK00_EGROUP0_CTRL_EPATH_ENA=1
flx-config -d 0 set DECODING_LINK05_EGROUP0_CTRL_EPATH_ENA=1
sleep 1
echo "setting superchunk factor:"
flx-config -d 0 set SUPER_CHUNK_FACTOR_LINK_00=0x0c
flx-config -d 0 set SUPER_CHUNK_FACTOR_LINK_05=0x0c
flx-config list | grep SUPER_CHUNK_FACTOR_LINK_00
flx-config list | grep SUPER_CHUNK_FACTOR_LINK_05
sleep 1
echo "loading pattern: FixedHits_A_emuconfig"
sleep 1
flx-config -d 0 load ${DBT_AREA_ROOT}/dtp-patterns/EMUInput/FixedHits_A_emuconfig
sleep 1

echo "running fdaq on SLR 0:"
fdaq -d 0 -t 8 -X -T out.bin > $TEST_LOG &

echo "Run hit finding (mask all channels execpt 0):"
hfButler.py flx-0-p2-hf init
hfButler.py flx-0-p2-hf cr-if --on --drop-empty
hfButler.py flx-0-p2-hf flowmaster --src-sel gbt --sink-sel hits
hfButler.py flx-0-p2-hf link hitfinder -t 20
hfButler.py flx-0-p2-hf link mask enable -c 1-63
hfButler.py flx-0-p2-hf link config --dr-on --dpr-mux passthrough --drop-empty

echo "enable emulator on SLR 0:"
femu -d 0 -e

sleep 8
echo "test complete, log file: ${TEST_LOG}"
echo "quick summary: "
tail -n 4 $TEST_LOG