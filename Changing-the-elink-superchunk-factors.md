You can do this either using the felix UPS product in the dune-daq software or a custom build of the felix software suite provided by ATLAS tDAQ

To use the ups product make sure to setup your DUNE-DAQ workspace following the instructions [https://github.com/DUNE-DAQ/minidaqapp/wiki/Instructions-for-setting-up-a-v2.6.0-development-environment](here).

You also need to make sure that the felix ups product is part of dbt-settings e.g. `"felix  v1_1_2  e19:prof"`
in `dune_externals`.

then run:
```
dbt-workarea-env
```

to setup the workspace including the ups product.

In order to enable links, the corresponding registers need to be set: `DECODING_LINK00_EGROUP0_CTRL_EPATH_ENA`, where LINK marks the link identifier. In order to enable the 10 links on the card (5-5 on the 2 SLRs), do this:

```
for i in $(seq 0 4); do flx-config -d 0 set DECODING_LINK0${i}_EGROUP0_CTRL_EPATH_ENA=1; done;
for i in $(seq 6 9); do flx-config -d 0 set DECODING_LINK0${i}_EGROUP0_CTRL_EPATH_ENA=1; done;
for i in $(seq 10 11); do flx-config -d 0 set DECODING_LINK0${i}_EGROUP0_CTRL_EPATH_ENA=1; done;
```

Now you can check the superchunk factor for each elink by listing the register values using `flx-config`:
```
flx-config list | grep SUPER
```
and you will get an output similar to:

```
0x2de0 [RW 07:00]                 SUPER_CHUNK_FACTOR_LINK_00                0x01  number of chunks glued together
0x2df0 [RW 07:00]                 SUPER_CHUNK_FACTOR_LINK_01                0x01  number of chunks glued together
0x2e00 [RW 07:00]                 SUPER_CHUNK_FACTOR_LINK_02                0x01  number of chunks glued together
0x2e10 [RW 07:00]                 SUPER_CHUNK_FACTOR_LINK_03                0x01  number of chunks glued together
0x2e20 [RW 07:00]                 SUPER_CHUNK_FACTOR_LINK_04                0x01  number of chunks glued together
0x2e30 [RW 07:00]                 SUPER_CHUNK_FACTOR_LINK_05                0x01  number of chunks glued together
0x2e40 [RW 07:00]                 SUPER_CHUNK_FACTOR_LINK_06                0x01  number of chunks glued together
0x2e50 [RW 07:00]                 SUPER_CHUNK_FACTOR_LINK_07                0x01  number of chunks glued together
0x2e60 [RW 07:00]                 SUPER_CHUNK_FACTOR_LINK_08                0x01  number of chunks glued together
0x2e70 [RW 07:00]                 SUPER_CHUNK_FACTOR_LINK_09                0x01  number of chunks glued together
0x2e80 [RW 07:00]                 SUPER_CHUNK_FACTOR_LINK_10                0x01  number of chunks glued together
0x2e90 [RW 07:00]                 SUPER_CHUNK_FACTOR_LINK_11                0x01  number of chunks glued together
```

To change the register values run `flx-config set` for each register listed above so changing the first superchunk factor to 0x0c:
```
flx-config set SUPER_CHUNK_FACTOR_LINK_00=0x0c
```

and then rerun `flx-config list | grep SUPER` to check all the values changed. The superchunk factor is changed to 0x0c as the readout software is prepared to receive chunks with an aggregation factor of 12.