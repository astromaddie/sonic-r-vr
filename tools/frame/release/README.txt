Sonic R VR for the Steam Frame
==============================

This is the Sonic R engine port (jnmartin84's decompiled and rebuilt game, with the
Frame's OpenXR stereo build on top), built for the Steam Frame's Linux ARM64. There's no
game data in here. You need your own copy of the 1998 PC release of Sonic R.

Install
-------
On the Frame (Desktop Mode terminal or SSH), in this folder:

    ./install-sonicr.sh

or from a computer that can SSH to the Frame:

    ./install-sonicr.sh --frame steamos@frame.local

It copies the game to ~/Games/SonicR and adds "Sonic R VR" to your Steam library at
120 Hz. Steam restarts once, so don't run it while you're playing. Run it again with a
newer download to upgrade; your game data, saves and settings aren't touched.

Your Sonic R files
------------------
The installer builds the game's data folder (~/.local/share/sonic-r-vr/data) from a ZIP
of your PC install:

  1. On a PC with Sonic R installed, zip the install folder, the one with GENERAL, BIN,
     CITY, ISLAND, RUIN, FACTORY, EMERALD, AI and SOUND in it. The folder in the ZIP must
     be called SONICR.
  2. Put the ZIP on the Frame in ~/Documents/SonicR and run ./install-sonicr.sh again.
     Or hand it over directly: ./install-sonicr.sh --zip /path/to/SonicR.zip (this works
     with --frame too, the ZIP is copied over for you).

Only the game folders and music it needs are imported. Your ZIP isn't changed. You can
also run ~/Games/SonicR/import_sonicr_data.py yourself.

Controls (in VR)
----------------
Right Menu button is Start/Pause. A is jump and confirm. B or X accelerates and goes
back. Y changes camera. Left stick or D-pad steers and navigates. Bumpers and triggers
brake.

Uninstall
---------
    ./install-sonicr.sh --uninstall

removes the library entry and ~/Games/SonicR. Your data, saves and settings stay in
~/.local/share/sonic-r-vr/data.

Licence: upstream's. You can build and change it, but you can't sell it. See LICENSE.txt.
