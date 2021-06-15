This is a short set of instruction to exercise the internal FLX emulator:
* After this you will know how to manipulate the internal emulator, load and verify some data coming out of it.

You should already have: 
* Low-level FELIX tools in `$PATH`. The `dbt-setup-runtime-environment` should take care of that if `flxlibs` is present in your `dbt-settings`. 
* FLX configured according to instructions here:[Configure the FELIX card](https://github.com/DUNE-DAQ/flxlibs/wiki/Configure-the-FELIX-card).
 
By default all e-links and emulator are disabled when programming the FELIX, so you will need to enable them each time you re-program the card. You can do this by either using `flx-config` or using FLX tool _elinkconfig_. You can enable e-links (make sure they are set to FULLMODE), configure the emulator or load a generated config file.

**An important thing to remember here is if you don't have at least one elink enabled, the emulator will not receive/transmit any data. The data rate will be proportional to the number of links enabled.**