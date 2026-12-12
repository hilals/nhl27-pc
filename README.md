<div align="center">

# 🏒 FACEOFF: NHL 27 on PC

### Play **NHL 27** on your Windows PC: menus at 30 fps, play at 60.
*One launcher picks the emulator build, sets it up and starts the game. Brought to you by [Puck Peak](https://www.puckpeak.com).*

[**⬇ Download the latest version**](../../releases/latest)
&nbsp;·&nbsp; [Quick start](QUICKSTART.md) &nbsp;·&nbsp; [What's new](CHANGELOG.md)

[![Join the Puck Peak Discord](https://img.shields.io/badge/Discord-Join_Puck_Peak-5865F2?style=for-the-badge&logo=discord&logoColor=white)](https://gg.puckpeak.com)
[![Buy me a coffee](https://img.shields.io/badge/Ko--fi-Buy_me_a_coffee-FF5E5B?style=for-the-badge&logo=ko-fi&logoColor=white)](https://ko-fi.com/iksperial)

Questions, news and help: **[gg.puckpeak.com](https://gg.puckpeak.com)**<br>
Support the development, updates and maintenance: **[Buy me a coffee](https://ko-fi.com/iksperial)** ☕

<img src="docs/shot_play.png" width="720" alt="The Faceoff launcher, ready to play NHL 27">

</div>

## 🔧 About this fork

**What is this?** An unofficial version of [Faceoff](https://github.com/MatusRiedl/nhl27-pc-faceoff) v0.60.0 that fixes
a visual bug and adds HDR and a few conveniences. Everything else is the official Faceoff, so if you already use it,
nothing about how you play changes. HDR is off until you switch it on.

**What you get**
- **HDR.** NHL 27 sends a real HDR10 picture when the emulator reports an HDR display. Switch it on with the small
  **HDR Settings** window (see below). It needs Windows HDR turned on for your screen and works best fullscreen (windowed
  HDR cost about 10 fps in tests).
- **DLSS 5 together with HDR.** The official build skips the DLSS 5 pass while HDR is on. This version runs it on HDR
  pictures: the picture is brought to a normal brightness range for the model, then the highlights are put back. DLSS 5 also
  keeps running through the gaps in replays and cutscenes instead of switching on and off, which removed the dark and bright
  flashing seen there.
- **No more white sparkles.** In the official build, bright white specks flicker on the ice and boards in cutscenes: the
  intro, line changes, goal celebrations and replays. This version removes them. (It was a timing bug in how one lighting
  step is run on the graphics card. Seen and fixed on an NVIDIA RTX 4090; other cards are untested.)
- **Use your game folder as it is.** If your NHL 27 files come as packed files (`ampr_zstd.index` plus `ampr_zstd-001.pak`,
  `-002.pak` and so on), Faceoff can now read them directly. You no longer have to unpack them first, which saves time and
  disk space.
- **Steadier play out of the box.** Two behind-the-scenes performance settings are switched on by default. They were
  tuned on my PC, so results on yours may differ; they can be changed in the build's `cfgGlobal.json`.

**How to get it**
- **Easiest:** download `Faceoff-nhl27-hilals-v0.60.0-full.zip` from the [latest release](../../releases/latest), unzip it
  anywhere and run `Faceoff.exe`. It already includes the launcher and has this version selected.
- **Already use Faceoff?** Download `nhl27-hilals-v0.60.0-fix-only.zip`, unzip it into Faceoff's `builds` folder and pick
  `nhl27-hilals` under **Emulator build**. Your settings stay as they are, and you can switch back any time.

**Turning HDR on.** Turn on Windows HDR for your screen (Settings, System, Display, Use HDR). Then double-click
`HDR Settings.cmd` in the Faceoff folder (it is in the full zip; with the fix-only zip, download `HDR-Settings.zip` from the
release and put its two files next to `Faceoff.exe`). Tick **Enable HDR** and press **Save**; it takes effect the next time
you start the game. The window can also set how bright the game thinks your screen is. On my OLED monitor the brightness
rose and fell during play in its Peak 1000 HDR mode (most likely the monitor's own dimming for large bright areas, such as
the ice) and was steady in TrueBlack 400, so if you see that, try your monitor's HDR mode first. Without Windows HDR the
game should stay in normal SDR (by the code; I have not tested it on a PC with HDR off).

The first start on a new build compiles shaders and can stutter for a few minutes. Play a bit, close the game, start it
again, then judge. Tested on one PC (RTX 4090, one OLED monitor).

**Technical details.** The sparkles came from the light-list compute shader `0x0d5af17fcd6f6392`, which assumes its 64 lanes
run in lockstep. The emulator runs them as 32-lane halves, and NVIDIA GPUs do not keep halves in step, so the list came out
wrong. A workgroup barrier before that shader's shared-memory reads and adds fixes it (`KYTY_DBG_LDS_BARRIER=0` turns it
off). The performance defaults are `KYTY_ASYNC_SUBMIT=1` and a 512 KiB `KYTY_READBACK_WINDOW_KIB`. HDR is the existing
`--hdr` flag (add it to `extra_args` in the build's `cfgGlobal.json`). New keys: `KYTY_DLSS5_HDR=1` (run DLSS 5 on HDR
pictures; `0` skips it as before), `KYTY_DLSS5_MAX_STALE` (presents DLSS 5 may go without new motion data before it pauses,
default 30, the official value is 3), `KYTY_DLSS5_HDR_PAPER` (nits treated as white for the model, default 203) and
`KYTY_DLSS5_HDR_KNEE` (default 0.80), and `KYTY_HDR_PEAK_NITS` / `KYTY_HDR_FULLFRAME_NITS` (the display brightness the game is
told, default 1000 and 80). An SDR to HDR10 conversion for games that stay SDR (`KYTY_SDR_TO_HDR`) is included but NHL 27
does not need it.

If it is useful to you, you can support my work: **[ko-fi.com/hishak](https://ko-fi.com/hishak)**. Faceoff itself is the
work of its original author: **[ko-fi.com/iksperial](https://ko-fi.com/iksperial)**.

## ✨ What you get

- 🖥 **A launcher, not a pile of scripts.** Unzip, start `Faceoff.exe`, point it at your NHL 27 folder and press
  **Play NHL 27**. Faceoff checks the game, the emulator and the shader cache and shows a check mark for each.
- ⚡ **A tuned emulator.** NHL 27 runs on our build of [duy64/KytyPS5-nhl](https://github.com/duy64/KytyPS5-nhl), a
  KytyPS5 fork: the game's own frame pacing (30 fps menus, 60 fps play), PGO and AVX2 builds, and fixes for Be a Pro
  crashes and broken images. v0.10 added smoother play (batched memory faults, locks that stop burning the CPU);
  v0.20 added a retrained speed profile, lazy shared writes at every frame rate and pipelines built at start-up;
  v0.30 compiles the shaders on screen first and builds pipelines in the background; v0.40 fixes the full-match
  GPU hang and commits about 5 GB less memory; v0.50 is for weaker PCs: less video memory, a 1080p game output and
  recommended settings; v0.55 adds a frame rate setting up to Unlimited, steadier frames on weaker PCs and no shader
  rebuild in play after an update; v0.60 starts faster, waits less for the card and adds game volume and language.
- 🔀 **Pick your build.** A dropdown on the Play tab lists the newest build and the builds on your PC. Every update
  selects the new build; older ones stay so you can switch back. Downloads are checked against their SHA-256.
- 🎛 **Graphics tab.** Resolution (720p to 4K; the game renders a share of it, so lower is faster), windowed or
  fullscreen, Keep 16:9 or Stretch on an ultrawide or 4:3 screen, the upscaler (the game's own FSR 2, NVIDIA DLSS or
  Intel XeSS) with quality presets, DLSS frame generation 2x/3x/4x (experimental, RTX 40/50), DLSS 5 (experimental,
  any RTX card), sharpening, **Frame rate** (60, 120, 144 or Unlimited; menus at 60 if you want), and an Advanced
  section. **Use recommended settings** picks settings for a card with 8 GB or less. Trophy pop-ups on the Play tab.
- 📁 **Game folder check.** Faceoff names the missing or wrong-size files in your game folder before you play.
- 🌐 **Multiplayer tab (ALPHA).** Online play through a community server, as a test. Sign-in with an existing ID is tested; making a new ID and full online matches are not.
  The tab also shows who plays now and the live games on a moving rink. [How to play online](docs/online.md).
- 🔄 **Updates itself.** Faceoff checks for a new release at every start and every 30 minutes, then installs it and restarts by itself.
- 🔒 **Your saves stay put.** Saves, trophies and the shader cache live next to `Faceoff.exe`, shared by every build.
  Updates never touch them.
- 🧾 **Crash reports one click away.** After a crash Faceoff shows the play log and jumps to the error. **Make a report**
  puts the logs and the PC data in one zip for a bug report; Faceoff uploads nothing.
- 🏒 **The Puck Peak family.** Same look as Blueline and Overtime, with the app dock to jump between them.

<div align="center">
<img src="docs/shot_running.png" width="48%" alt="In game: the Play button shows the time played"> <img src="docs/shot_download.png" width="48%" alt="A build downloading, with progress in the status bar">
<img src="docs/shot_log.png" width="48%" alt="The play log after a crash, with Jump to error and Copy log">
</div>

## 🚀 Get started

1. Download `Faceoff-v0.60.0.zip` from the [release page](../../releases/latest) and extract it anywhere you can write
   to (not inside `Program Files`, at least 2 GB free).
2. Start `Faceoff.exe`. Windows SmartScreen warns because the exe is not signed: choose **More info**, then
   **Run anyway**.
3. **Browse** to your NHL 27 folder, the one that holds `eboot.bin`.
4. Press the green **Play NHL 27** button. The first arena load stutters for 30 s or longer while shaders compile;
   that happens once.

**Coming from RC5:** Faceoff offers the update by itself and keeps your saves and shader cache. Take the new
`Faceoff.exe` out of the release zip once and put it over the old one: RC5's launcher reads 0.10.x and later as older. From v0.10.0 on, everything updates by itself.

Step by step, with controls and troubleshooting: [QUICKSTART.md](QUICKSTART.md).

## What you need

- Windows 10 or 11, 64-bit.
- A CPU with AVX2 (Intel Haswell / AMD Zen or newer). Without AVX2 the game won't start.
- 16 GB of RAM at least (tight: close other large apps; tested with an imitation of a 16 GB PC, not on a real one);
  32 GB recommended. About 8-9 GB of video memory at 1440p. With 8 GB or less, use 1080p (**Graphics tab → Use
  recommended settings**).
  Windows also needs room to commit about 28 GB for a match (RAM plus pagefile), so keep the pagefile
  system-managed and close other large apps. Faceoff's **This PC** card shows whether your PC has that room.
- The latest Microsoft Visual C++ Redistributable (x64) and a current GPU driver.
- For frame generation (experimental): a GeForce RTX 40 or 50 series card (3x and 4x: RTX 50) and
  Hardware-accelerated GPU scheduling on in Windows (Settings → Display → Graphics).
- For DLSS 5 (experimental): any GeForce RTX card. Faceoff downloads NVIDIA's DLSS 5 file (276 MB) the first time.
- Your own dump of NHL 27: **PPSA34063, tested with 01.003.001**.

Tested on a Ryzen 7 9800X3D, an RTX 5080 and 32 GB of RAM. Other GPUs have not been tried here.

## Known issues

- **Short heavy moments** at a few points of a match, for example some goal replays: 1-6 s of slower frames.
- **Cards with 8 GB or less:** the game can slow to 10-20 fps for 2-5 s after a scene change, with single stops of up
  to about 2 s. **Use recommended settings** helps: in three test matches the stops added up to 12-14 s, against 22 s
  with the default settings (tested with an imitation of an 8 GB card).
- **Stutter** when a cutscene cuts to the next one, and when play starts.
- **Shadows** can look blocky in places.
- **Rare crashes:** inside the NVIDIA driver while compiling a shader on a fresh cache, while creating a Be a Pro
  player, and a silent exit right after the window opens.
- **Starting again right after closing** can fail with `could not reserve 13824 MB for guest direct memory`. Wait a
  few seconds and try again.
- **Frame generation** (experimental): input lag goes up a little, the HUD can smear in fast moves, and VSync is
  off from its first turn-on until you close the game. 3x, 4x and DLSS 5 together with frame generation had little testing.
- **A broken intro picture** now and then.
- **Unlimited frame rate:** the frame rate goes up and down with the scene (50-120 fps on the test PC). Use 60 if you
  want even frames.
- If your profile shows "Sign in required", press OK. Offline modes work; online play is ALPHA (Multiplayer tab, see
  [docs/online.md](docs/online.md)).
- The upstream known bugs (jersey cloth, some skin tones, facial hair, bright pixels, logos) are unchanged.

Hit a crash? Press **Make a report** in Faceoff's Log window and send the zip on [Discord](https://gg.puckpeak.com).

## How it works

| Part | What it does |
|---|---|
| `Faceoff.exe` | The launcher (pywebview): game folder, build picker, settings, auto-update, crash log |
| `builds/<build>/` | One emulator build each: `kyty_emulator.exe`, its `cfgGlobal.json` and assets |
| `_SaveData`, `_Trophies`, `_PipelineCache` | Saves, trophies and the shader cache, next to `Faceoff.exe`, shared by every build |
| `src/` (this repository) | The emulator source: KytyPS5 with the NHL 27 changes |
| `tools/nhl27/` | The start script and settings shipped in the zip |

The emulator runs with the Faceoff folder as its working folder, so whichever build you pick, it uses the same saves
and cache. `Play-NHL27.cmd` is a plain fallback that starts the build Faceoff last picked. Don't start
`kyty_emulator.exe` directly: it would run without the NHL 27 settings.

## What this project does not ship

No game files, eboot, firmware, keys or extracted EA assets are in this repository or in the release. You need your
own legally obtained copy of NHL 27.

## Credits

duy64 (KytyPS5-nhl and its NHL 27 fixes), nmzik, TheCruZ, Artyom Zabroda, superkeka, pengui07, pargi and the
[KytyPS5](https://github.com/KytyPS5/KytyPS5) authors, on top of the original [Kyty](https://github.com/InoriRus/Kyty).
AnyPS5 (boykopovar) was used as a reference only; no code was copied from it.

Upscaling SDKs (binaries only, under their own licences; the texts are in `builds/rc12/licenses/` in the release zip):
Intel XeSS SDK 3.0.2 (XeSS Super Resolution, (c) Intel Corporation, `libxess.dll`) and the NVIDIA DLSS SDK 310.9.16
NGX library, (c) NVIDIA Corporation, linked into the emulator, with its `nvngx_dlss.dll`. DLSS needs a GeForce RTX
card and a recent NVIDIA driver.
Frame generation uses NVIDIA DLSS Frame Generation (`nvngx_dlssg.dll`, (c) NVIDIA Corporation, NVIDIA RTX SDK
licence) through the NVIDIA Streamline SDK 2.14.16 (`sl.*.dll`, MIT licence). It needs a GeForce RTX 40 or 50
series card.
DLSS 5 uses NVIDIA's DLSS 5 file (`nvngx_dlssnr.dll`, (c) NVIDIA Corporation), which Faceoff downloads when you
turn DLSS 5 on; it is not in the release zip. The emulator loads it through its own small forwarder
(`nvngx.dll_dlssnr.dll`, built from `src/dlss5Forwarder/`).
NVIDIA, GeForce RTX, DLSS, Intel and XeSS are trademarks of their owners; this project is not affiliated with or endorsed by them.

The changes, measurements and notes were made with an AI coding assistant (Claude) driving the builds, test runs and
log analysis; play testing is by hand. Each release's details are in [CHANGELOG.md](CHANGELOG.md).

## Disclaimer

Faceoff is an unofficial fan project by [Puck Peak](https://www.puckpeak.com). It is not affiliated with, endorsed by
or sponsored by Electronic Arts, EA SPORTS, Sony Interactive Entertainment, the NHL or the NHLPA. All trademarks
belong to their owners. Faceoff is free and nothing is sold; donations are voluntary and unlock nothing.

## License

The emulator is [GPL-2.0](LICENSE); bundled libraries' licences are in `licenses/` in the release zip. The source of
each release is tagged in this repository (the release page's "Source code" downloads); releases up to v0.10.1 also
attach it as `*-src.zip`.
