## Initial setup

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

First ensure you have setup a dunedaq-v2.8.2 enivronmet, following these instructions: https://github.com/DUNE-DAQ/minidaqapp/wiki/Instructions-for-setting-up-a-v2.8.2-development-environment


Clone dtp-pattens in your working directory, a repository containing fake data patterns to test with the FELIX:

```bash
git clone ssh://git@gitlab.cern.ch:7999/dune-daq/readout/dtp-patterns.git
```

### DTP software:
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