# Sonic R

## Steam Frame

This is my fork of [jnmartin84/sonic-r](https://github.com/jnmartin84/sonic-r), the decompiled
and rebuilt Sonic R engine. On the Frame it's a native Linux ARM64 build using OpenXR, with no
streaming PC or x86 translation. It's a third-person game in stereo: each eye gets its own render
of the scene, with a chase camera, head tracking, the Frame's controllers and a stereo HUD and menu
panel. `SONICR_VR=0` builds the flat game instead.

You need your own copy of Sonic R (the 1998 PC release). The importer in the package turns your
game ZIP into the data folder. No game data is included.

### Install

Download the install ZIP from the [latest release](https://github.com/astromaddie/sonic-r-vr/releases/latest).
You need your own copy of the 1998 PC release of Sonic R. Unzip it and run this on the Frame, in a
terminal or over SSH:

```sh
./install-sonicr.sh
```

From a computer that can SSH to the Frame, use `./install-sonicr.sh --frame steamos@frame.local`
instead. It adds Sonic R VR to your library at 120 Hz, and Steam restarts once while it does that.
For your game files, zip your PC install folder so the ZIP's top folder is called SONICR, put it in
`~/Documents/SonicR` on the Frame and run the installer again (or pass `--zip /path/to/SonicR.zip`).
The release notes have the details.

### Building it yourself

The Frame build runs in Docker and needs a local ARM64 image called `mariokart64recomp-frame:latest`
that isn't published anywhere. So a fresh clone can't make the package yet. You can still build
the game directly on ARM64 Linux with `make`. The
[Frame build guide](tools/frame/README.md) has the details and the controls.
The [VR architecture](docs/VR_ARCHITECTURE.md) covers the renderer and camera. It's a personal
project, so I'm not promising support.

The license is upstream's: you can build and change the code, but you can't sell it in any form.
See [LICENSE](LICENSE). The rest of this page is the upstream README.

---

Here you will find a reimplementation of *Sonic R* (the 1998 Sega PC release),
decompiled from the original executable and rebuilt as modern, portable C.
It runs natively on **Windows, macOS, and Linux** (via SDL2) and on the **Sega Dreamcast**
(via KallistiOS), sharing one game-logic codebase across all targets.

## AI Disclosure
This project is the product of several months of reverse-engineering and 
x86-to-C translation done with the use of Ghidra and Claude Code
(using Opus 4.6, Opus 4.8 and Fable 5). 

This has been extensively tested and validated against live WinDbg sessions running 1998 SONICR.EXE,
along with playtesting by many *detail-oriented* Sonic R fans (special thanks to Mittens, Tongara and Neo.charmy).

We ran out of identifiable differences in single-player gameplay behavior that could be attributed to anything other than switching from 80-bit x87 floating point to IEEE floating point math (or using modified game data).

If this use of AI is in conflict with your personal beliefs or values, please leave this page now. Thanks.

## Play

> **You supply your own game data.** This port is **only the game engine** — it
> does **not** include Sonic R's assets. You must own a copy of the game.

- **▶ Windows, macOS & Linux** → **[docs/desktop.md](docs/desktop.md)**
- **▶ Sega Dreamcast** → **[docs/dreamcast.md](docs/dreamcast.md)**

Each guide is self-contained: how to get or build it, the game data you supply,
controls, network play, saves, and troubleshooting for that platform.

## Legal & credits

I personally report every for-sale listing of my ports that are brought to my attention. I will get your 15 year old 100% feedback eBay account terminated.

Sonic R and its characters, trademarks, and game assets are the property of
Sega. This is a from-scratch reimplementation of the game engine — it contains
no original Sega code — and you must own a copy of Sonic R to supply the track,
model, texture, and music data needed to play.

A few small supporting assets are bundled under `DATA/` for convenience: the
custom network player platform icons (`NET01.RAW`) and the pre-encoded sound fx.
Everything else must come from your own copy of the game.

This is a non-commercial preservation project and is not affiliated with or
endorsed by Sega.

If you sell this, I hope all the bad things in life happen to you and only to you.
