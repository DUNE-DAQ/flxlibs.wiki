## Initial setup
---
### Bash script to run integration tests with `fdaq` and hitfinding enabled

[bash script to run fadaq with hitfinding enabled](files/run_test_fdaq_hf.sh)

---

### Firmware:
Download a copy of the FELIX firmware [here](https://dune-fw.web.cern.ch/dune-fw/?dir=felix-pie/tags/v2.0.0/latest).

*Note, to get the 10 link build with the TPG firmware download the file starting with `flx712-dune-ipbus-pod-10hf`*

To program the FELIX card, you can use Vivado if you have not setup a dunedaq envirnomnent (see below), otherwise, you can use the low level tool `fflashprog` to flash the correct partition on the card. Each method uses a different file type, both of which are provided in the download.

#### Vivado:
To program with Vivado, you need to ensure you have X-11 forwarding or a VNC if you are connecting to the machine remotely, a copy of the .bit file of the firmware and can run as `sudo` or `root` on the machine you are working on. Run vivado:
```bash
vivado
``` 

and a GUI should appear, under Tasks select the option "Open Hardware Manager", then "tools" -> "open new target". This will open a window where you can connect to hardware locally or via a remote server. Assuming this is the machine with the FELIX card installed connect to local server and in the next window look for a hardware device (bottom table) with the device name including `xkcu115`. Click next then finish. You should see the device appear on the hardware tab on the left. Now click "tools" -> "program device" -> "xkcu115" and then specify the bitstream (.bit) file and click program. I the programming worked then you should see no errors in the tcl console (some warnings may appear but can be ingored), and now you can close vivado and reboot the machine with the FELIX card:

```bash
sudo reboot
```

#### `fflashprog`:
To program with `fflashprog` ensure you have a copy of the .mcs file of the firmware, already have a working dunedaq environment or a copy of the low level tools and can run as `sudo` or `root` on the machine you are working on. Then run the commands:

```bash
fflashprog -c 0 -f 3 <.mcs file to program> prog
```
to program the FELIX card (card number denoted by `-c`). Then to check if the firmware is programmed with the correct firmware:
```bash
fflashprog -c 0 -f 3 <.mcs file to program>
```
Finally reboot the machine with the FELIX card:
```bash
sudo reboot
```
*Note, the -f command indicates which partition to program, if programming on partition 3 doesn't work, run `flx-info` to get the correct partition number or program the card using vivado.*

### Drivers:

To install drivers for the FELIX card follow the instructions to setup local drivers:

https://github.com/DUNE-DAQ/flxlibs/wiki/Local-driver

Ensure the FELIX is programmed, the first check is to enable and get the status of the drivers:

```bash
sudo <location of local drivers>/drivers_flx start
sudo <location of local drivers>/drivers_flx status
```

if you see the following output after starting the drivers:

```bash
Starting cmem driver 
major number for cmem_rcc is 238

Starting io_rcc driver 
major number for io_rcc is 237

2 flx PCIe endpoints found
Starting flx driver 
major number for flx is 236
creating node /dev/flx0
creating node /dev/flx1
```

then it has successfully worked, if you see errors, then reboot the machine and try again.

*Note you can ignore error messeges about regmap verision mismatches*

### DUNEDAQ software:

First ensure you have setup a dunedaq enivronmet, following these instructions:
[https://dune-daq-sw.readthedocs.io/en/latest/packages/daq-buildtools/#running-a-release-from-cvmfs](https://dune-daq-sw.readthedocs.io/en/latest/packages/daq-buildtools/#running-a-release-from-cvmfs)


Clone dtp-pattens in your working directory, a repository containing fake data patterns to test with the FELIX:

```bash
git clone ssh://git@gitlab.cern.ch:7999/dune-daq/readout/dtp-patterns.git
```

### DTP software (only for dunedaq versions less then v2.10.0):
To test hitfinding with the appropriate firmware, `dtp-controls` and `wupper-toybox` are needed to control the TPG (***Note `wupper-toybox` to be replaced with `DUNE-DAQ/uhallibs`***).

In your `sourcecode` directory, clone `wupper-toybox`:

```bash
git clone ssh://git@gitlab.cern.ch:7999/dune-daq/readout/wupper-toybox.git
```

and make a clean build of the dunedaq software:

```bash
dbt-build.sh -c
```

Next, clone `dtp-controls` in the working directory:

```bash
git clone ssh://git@gitlab.cern.ch:7999/dune-daq/readout/dtp-controls.git -b aearle/felixSupport
```

to begin using `dtp-controls`:

```bash
source dtp-controls/env.sh
```

Each time you open a new session, alongside setting up the dunedaq environment you must also setup `dtp-controls`, so the full set of startup commands are:

```bash
source /cvmfs/dunedaq.opensciencegrid.org/setup_dunedaq.sh
setup_dbt dunedaq-v2.8.2
dbt-workarea-env
source dtp-controls/env.sh
```

## Running tests without hitfinding

***Note all scripts will test the low level tools from the software suite***

### Test low levels tools and readout ADC data with `fdaq`:

Now you should be able to run the test script which will do the following:

- low level tools `flx-reset`, `flx-init` and `flx-info`
- enable elinks and set superchunk factor of a single link using `flx-config`
- load the internal emulator with a fake data pattern FixedHits_A

To readout data from FELIX playing pattern file FixedHits_A from the internal emulator:

```bash
./run_test_fdaq.sh
```

If the test ran successfully then you should see an output binary file containing ADC data readout by the FELIX.

### Readout ADC data with `nanorc`:
**Note to use nanorc properly you must be able to ssh to localhost without a password**

First you must create a minidaq configuration capable of reading out raw data from a real FELIX card. *It is ususally best to do this in a new directory as a lot of output files can be produced and replaced without warning*

To create the configuration run the command

```bash
python -m minidaqapp.nanorc.mdapp_multiru_gen -f -e -n 1 --enable-raw-recording mdapp
```

which will create minidaq configuration files in the directory `mdapp`, for one link.

***To enable raw recording during readout you need the file record_cmd.json in your directory, otherwise no data is recorded in the binary files.***

To readout raw ADC data with the dunedaq software run the following test script:

```bash
./tests/run_test_readout_ADC.sh <minidaq config directory> <run number>
```

e.g.

```bash
./tests/run_test_readout_ADC.sh mdapp 001
```

you should see output files produced (one per link), trigger records in .hdf5 file format, info files and log files per application module.

## Running tests with hitfinding
The following tests assume you have followed setup in the **DTP software** section.
### Test low levels tools and readout ADC+TP data with `fdaq`:
To readout data from FELIX playing pattern file FixedADC_A from the internal emulator and hitfinding:

```bash
./run_test_fdaq_hf.sh
```

If the test ran successfully then you should see an output binary file containing ADC data readout by the FELIX and an additional binary file containing the TP data readout by the FELIX.
Alternatively, you can run the same test except play data from the wibulator:

```bash
./run_test_fdaq_wib.sh
```

If the test ran successfully then you should only see an output binary file containing the TP data readout by the FELIX.

### Test low level tools and run `test_tp_elinkhandler_app`
To run low level tools and `test_tp_elinkhandler_app` run the script:

```bash
./run_test_tp_elinkhandler.sh
```

This test will produce an output log file of the test app, and will dump some TP data in a binary file.

### Readout ADC + TP data with `nanorc`:
**TBD**

***Need to upload test scripts and record_cmd.json***