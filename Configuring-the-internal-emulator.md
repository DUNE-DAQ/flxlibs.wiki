This is a short set of instruction to exercise the internal FLX emulator:
* After this you will know how to manipulate the internal emulator, load and verify some data coming out of it.

You either use the felix UPS product in the dune-daq software or a custom build of the felix software suite provided by ATLAS tDAQ.

To use the ups product make sure to setup your DUNE-DAQ workspace following the instructions [https://github.com/DUNE-DAQ/minidaqapp/wiki/Instructions-for-setting-up-a-v2.6.0-development-environment](here).

You also need to make sure that the felix ups product is part of dbt-settings e.g. `"felix  v1_1_2  e19:prof"`
in `dune_externals`.

then run:
```
dbt-workarea-env
```

to setup the workspace including the ups product.

---

By default all e-links and emulator are disabled when programming the FELIX, so you will need to enable them each time you re-program the card. You can do this by either using `flx-config` or using FLX tool _elinkconfig_. You can enable e-links (make sure they are set to FULLMODE), configure the emulator or load a generated config file.

**Note to use the internal emulator make sure at least one elink is enabled for the specific SLR. The data rate will be proportional to the number of links enabled.**

Make sure the emulator is enabled using the following command:
```
femu -d <device number, 0 or 1> -n/e < disable/enable the emulator>
```
for more options:
```
femu --help
```

To upload a configuration file to the emulator:
```
flx-config -d <device number, 0 or 1> load <config file>
```
---

Configuration files which allows the emulator to play 64 wib frames in 33b format can be found here :[dtp-patterns/EMUInput](https://gitlab.cern.ch/dune-daq/readout/dtp-patterns/-/tree/master/EMUInput).

To generate more simple configurations, you can run the emuConfigGen app in flxlibs (to be done)

---
The output then can be checked with the following command:
```
fdaq -d <device number, 0 or 1> -t 5 <no. of seconds to run> -e <enable internal emulator> file_name.bin < binary output file optional>
```
The output screenshot after an example <link to the file> is loaded through emulator:

```(dbt-pyvenv) [eu18461@it043261 work]$ fdaq -d 0 -t 5 -e 
==> JUMBO version
Consume FLX-device data while checking the data (blockheader and trailers),
counts errors including chunk truncation, halts when the memory buffer is near overflowing.
Also counts chunk CRC errors.
Opened FLX-device 0, firmw FLX712-FM-6chan-1910282359-GIT:dune/v1./358, trailer=32bit block=4K, buffer=1024MB
**START(emulator)** using DMA #0 polling
  Secs | Recvd[MB/s] | File[MB/s] | Total[(M)B] | Rec[(M)B] | Buf[%] | Wraps
-------|-------------|------------|-------------|-----------|--------|-------
     1         881.1          0.0         881.1           0        1       0
     2         883.1          0.0        1764.2           0        1       1
     3         882.7          0.0        2646.9           0        1       2
     4         883.2          0.0        3530.1           0        1       3
     5         881.6          0.0        4411.7           0        1       4
**STOP**
-> Data checked: Blocks 1073683, Errors: header=0 trailer=0
Exiting..
```
you can see Recvd [MB/s] is around 800 due to only one elink was enabled. The output can be analysed using _edump_ or decoding the binary file.
 