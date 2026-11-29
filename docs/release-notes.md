Native aarch64 LAN plugin for **Bambu Studio 2.9.x** and **OrcaSlicer 2.4.x**, tested with a Bambu Lab A1 in Bambu Studio.

This release targets Bambu Studio **2.9.2** (`02.09.02`): Studio 2.9.2 rejects older builds of this plugin and replaces them with Bambu's x86-64 one. Also adds the Bambu Lab P3C and always reports a plain IPv4 address in discovery, which Studio 2.9.2 now requires.

Install: close the slicer, extract the tarball, then run:

- `./install.sh`: Bambu Studio flatpak
- `./install.sh --native`: Bambu Studio, non-flatpak
- `./install.sh --orca`: OrcaSlicer, non-flatpak
- `./install.sh --orca-flatpak`: OrcaSlicer flatpak

Add `--uninstall` to restore the original files.

Live camera: A1/P1 (JPEG, port 6000) and, untested on real hardware, X1 and newer models (RTSPS H.264, port 322).

`COMPAT` lists the exact slicer versions. See the README for supported printers and features. LAN only: no Bambu cloud, no SD-card file browser.
