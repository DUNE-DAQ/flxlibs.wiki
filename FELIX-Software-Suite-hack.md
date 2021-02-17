## Clone and checkout FELIX software
1. Clone the following repository:
   https://gitlab.cern.ch/atlas-tdaq-felix/software

2. Clone all the repositories:
      `./clone_all.sh ssh`

   Or if you have a kerberos ticket:
      `./clone_all.sh krb5`

3. Setup FELIX environment:
   ```
   source cmake_tdaq/bin/setup.sh x86_64-centos7-gcc8-opt
   ```

4. Wget the "hack" script from this repository, that overrides the CMake and GCC versions:
   

5. Do the following steps:
   ```
   source change-compiler.sh 
   cmake_config x86_64-centos7-gcc8-opt
   cd x86_64-centos7-gcc8-opt
   make -j
   cd ..

   ```
   