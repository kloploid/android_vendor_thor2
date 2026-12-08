# android_vendor_thor2

LineageOS for the ALT AT-M140 "MIVE Style Folder 2" (`thor2`), a keypad flip phone with an external screen.

This repository goes in `vendor/thor2` of a LineageOS source tree. With its patches to
`frameworks/base`, it turns a generic `arm64_bvN` GSI into a keypad phone: the D-pad and the
number keys work and wake the screen, the red key ends calls, the lid sleeps and wakes the phone,
the soft keys act as Menu and Back — and everything the user touches is in the
[NineTailsFlip](https://github.com/NineTailsFlip) look, from the first-time setup to the lock
screen.

## Features

- **Keys:** key layouts for the keypad and the PMIC keys; the D-pad wakes the screen; F1–F3,
  Camera, SOS and the lid handled by [ThorSubScreen](https://github.com/kloploid/android_packages_apps_ThorSubScreen).
- **No touchscreen needed:** no on-screen navigation buttons; D-pad focus reaches toolbars that
  normally block it.
- **The Nine apps built in:** launcher and Recents (L9), phone (P9), messages (M9), calendars and
  contacts (C9), gallery (G9), Telegram (TG9), keyboard (K9), clock (W9), news (R9), in place of their stock
  counterparts (Dialer, Messaging, Contacts, Etar, Glimpse, LatinIME and DeskClock are left out through
  `overrides`); their permissions are granted without asking, their notification listeners are on
  from the first boot, and G9 is the system gallery.
- **The system in the Nine look:** first-time setup (Setup), Settings, the status bar, the
  notification shade and quick settings (in Settings), the lock screen (Lock); dark theme, monospace font and black
  surfaces for what's left of AOSP.

## Device

| | |
|---|---|
| Model | ALT AT-M140, "MIVE Style Folder 2" |
| Codename | `thor2` |
| SoC | MediaTek MT6765 (Helio P35) |
| GPU | PowerVR GE8320 |
| RAM | 3 GB |
| Kernel | 5.10 GKI |
| Stock vendor | Android 12 (VNDK 31), 32-bit Android Go userspace |
| Form factor | Flip phone, 12-key keypad, D-pad, soft keys, external screen, Hall sensor on the lid |

## Status

Built with **LineageOS 23.2 (Android 16)**, target `lineage_arm64_bvN4`, using
[MisterZtr](https://github.com/MisterZtr)'s GSI manifest and patches, on a 64-bit vendor image
that carries PowerVR libraries from the TECNO Spark 20C (same SoC and GPU driver version).

| Area | State |
|---|---|
| Graphics, camera, Wi-Fi, Bluetooth, sensors, modem, keypad, lid | Working (October 2026) |
| Calls with a SIM card | VoLTE and P9's call screen working (November 2026) with vendor stage 5 or later and the two IMS settings below |
| Setup and K9 | Working (November 2026) |
| L9 as Recents (long press Menu), no navigation bar, Settings, Lock | Working (November 2026); the PIN on Lock not yet tried |
| Lock in place of every stock keyguard, the Nine shade | New in November 2026, not yet verified on the phone |

## Project structure

```
vendor/thor2/
├── thor2.mk                        # Product makefile: packages, key files, properties
├── apps/
│   ├── fetch.py                    # Downloads the NineTailsFlip apps' latest releases
│   ├── Android.bp                  # Preinstalls them (in /product)
│   ├── privapp-permissions-*.xml   # What Setup, Settings and Lock may do
│   ├── default-permissions-nine.xml # The Nine apps' runtime permissions, granted without asking
│   ├── sysconfig-nine.xml          # TG9 out of battery optimization
│   └── nine-l9-hiddenapi.xml       # Lets L9 manage tasks as the Recents screen
├── patches/
│   ├── apply.sh                    # Applies the patches below (safe to re-run)
│   ├── frameworks_base/            # 15 patches: key handling, lid, D-pad focus, Recents, lock screen, SystemUI
│   └── packages_apps_Launcher3/    # 1 patch: keypad navigation in the launcher
├── keylayout/
│   ├── mtk-kpd.kl                  # Keypad (mtk-kpd driver)
│   └── mtk-pmic-keys.kl            # PMIC keys: red key, volume
├── keychars/
│   └── mtk-kpd.kcm                 # Key character map (AOSP Generic.kcm, DEL falls back to BACK)
├── bootanimation/                  # The Nine boot animation and make.py, which draws it
├── trim/                           # Stock apps left out of the image
└── overlay/
    ├── framework/                  # Thor2FrameworkOverlay (RRO for android)
    ├── settingsprovider/           # Thor2SettingsProviderOverlay (RRO for com.android.providers.settings)
    ├── systemui/                   # Thor2SystemUIOverlay (RRO for com.android.systemui)
    └── lineage/                    # Thor2LineageOverlay (RRO for lineageos.platform)
```

## Key map

### Keypad (`mtk-kpd.kl`)

| Scancode | Android key | Wakes the screen | Notes |
|---:|---|:---:|---|
| 2 – 11 | `1` … `9`, `0` | ✓ | Number keys |
| 522 | `STAR` | ✓ | `*` |
| 523 | `POUND` | ✓ | `#` |
| 103, 108, 105, 106 | `DPAD_UP/DOWN/LEFT/RIGHT` | ✓ | Wakes through `config_wakeOnDpadKeyPress` |
| 28 | `ENTER` | ✓ | OK, in the middle of the D-pad |
| 580 | `MENU` | | Left soft key. A long press opens recent apps |
| 158 | `BACK` | | Right soft key |
| 172 | `HOME` | | |
| 14 | `DEL` | ✓ | Clear. Falls back to `BACK` outside text fields (`.kcm`) |
| 169 | `CALL` | ✓ | Green key |
| 59, 60, 61 | `F1`, `F2`, `F3` | ✓ | Contacts, messages, and notifications (a long press on F3 turns on cursor mode). ThorSubScreen assigns these and lets you change them |
| 212 | `CAMERA` | | Short press opens the camera, a long press toggles the flashlight (ThorSubScreen) |
| 142 / 143 | `SLEEP` / `WAKEUP` | | The lid (Hall sensor) closes / opens |

### PMIC keys (`mtk-pmic-keys.kl`)

| Scancode | Android key | Notes |
|---:|---|---|
| 116 | `ENDCALL` | Red key. During a call it ends the call. Otherwise it follows `END_BUTTON_BEHAVIOR` (home, sleep, or home then sleep). A long press opens the power menu |
| 115 | `VOLUME_UP` | |

## Overlays

**`Thor2FrameworkOverlay`** (target `android`)

- `config_wakeOnDpadKeyPress = true`: the D-pad wakes the screen. The keypad sits inside the flip, so it can't be pressed by accident while the lid is closed.
- **The Nine look for what's left of AOSP:**
  - dark theme by default (`config_defaultNightMode = 2`; this applies to fresh installs only);
  - the monospace system font (`monospace`, i.e. DroidSansMono, which has Cyrillic);
  - pure black backgrounds, dialogs and surfaces, with a white accent instead of a colour taken from the wallpaper;
  - toasts as a black box with a gray hairline and monospace text, system dialogs with square corners;
  - Material You's monochrome style on Lineage's pure black for SystemUI and the stock apps (set by Settings, `SystemLook`);
  - the boot animation: "nine" typed by a monospace cursor (`bootanimation/`, in place of Lineage's).

  The palette follows [nine-core](https://github.com/NineTailsFlip/nine-core)'s `Palette`.
- `config_defaultDialer` / `config_defaultSms`: P9 and M9 (see below) are the default phone and SMS apps.
- `config_showNavigationBar = false`: no on-screen Back/Home/Recents; the phone has them as keys.
- `config_recentsComponentName`: L9's Recents screen (see below), in place of Launcher3 Quickstep, which isn't in the image.
- No doze and no screen savers (`config_dozeComponent` empty, `config_dreamsSupported = false`): the screen just goes off, without SystemUI's DozeService keeping the display and its sensors in a doze state.

**`Thor2SystemUIOverlay`** (target `com.android.systemui`)

- `config_thor2DisabledStartables`: the parts of SystemUI it doesn't create or start (`frameworks/base` patch `0015`): the clipboard preview, media output and tap to transfer, stylus, Bluetooth keyboard and touchpad tutorials, fingerprint and face unlock, dreams and their complications, rear display, the full-screen hint, instant apps, slices, and debugging tools; and what Settings took over: the power menu (`GlobalActionsComponent`) the low-battery warning (`PowerUI`) and text toasts (`ToastUI`). What other parts of SystemUI call into directly stays.
- `enable_volume_ui = false`, `enable_safety_warning = false`: SystemUI shows no volume dialog; Settings' volume panel holds the audio service's volume controller (and patch `0018` keeps SettingsLib from taking it).
- `quick_settings_tiles_default = flashlight`: the stock quick settings are never shown (the Nine shade has its own tiles), so one tile instead of a dozen listening ones.

**`Thor2SettingsProviderOverlay`** (target `com.android.providers.settings`)

- `def_window_animation_scale = 0%`, `def_window_transition_scale = 0%`: no window and transition animations, so apps open and close at once (WM Shell plays them inside SystemUI, on a slow GPU). App animations (the animator duration) stay. These are defaults: they apply when the settings are first created, after a new install or a wipe.

**`Thor2LineageOverlay`** (target `lineageos.platform`)

- `config_deviceHardwareKeys = 71`, which is Home (1) + Back (2) + Menu (4) + Volume (64). These show up in *Settings → System → Buttons*. Camera (32) is left out on purpose, because ThorSubScreen handles it.
- `config_deviceHardwareWakeKeys = 71`.
- `config_longPressOnMenuBehavior = 2`: a long press on the left soft key opens recent apps: L9's screen, which `ro.config.thor2_recents` names for the `frameworks/base` patch `0005`.

`thor2.mk` also sets `ro.config.thor2_keypad_focus=true`, which a `ViewGroup` patch reads (see below).

## Left out of the image

`trim/Android.bp` keeps 27 stock modules out of the image with `overrides`; the list is also on the phone, in `/system/etc/thor2-removed-packages.txt`. Three of them ran all the time: Qualcomm's RIL helper `QcRilAm` (the phone is MediaTek), the secure element service (no NFC) and Lineage's equalizer AudioFX. The rest: the USB webcam mode, wallpaper and theme pickers, screen savers, Gallery2 (G9 is the gallery), NFC tags, printing, Bluetooth MIDI, the wallet, GSI installs, the accessibility menu, Camelot, Profiles, settings search, emergency info, device diagnostics, camera extensions and Aperture's lens launcher.

## Preinstalled apps

`apps/` puts [NineTailsFlip](https://github.com/NineTailsFlip)'s keypad apps into `/product`:

| App | What it is |
|---|---|
| [TG9](https://github.com/NineTailsFlip/tg9) | Telegram |
| [G9](https://github.com/NineTailsFlip/g9) | Gallery |
| [L9](https://github.com/NineTailsFlip/l9) | Launcher, the only one: the home screen and Recents (Launcher3 Quickstep is left out through `overrides`; `nine-l9-hiddenapi.xml` lets L9 open and close other apps' tasks) |
| [C9](https://github.com/NineTailsFlip/c9) | Calendars and contacts |
| [P9](https://github.com/NineTailsFlip/p9) | Phone, the default dialer |
| [M9](https://github.com/NineTailsFlip/m9) | Messages, the default SMS app |
| [K9](https://github.com/NineTailsFlip/k9) | Keyboard (Traditional T9 on nine-core), the keyboard in use from the first screen |
| [W9](https://github.com/NineTailsFlip/w9) | Clock: alarms, timers, stopwatch, world clock (Lineage's DeskClock is left out through `overrides`) |
| [R9](https://github.com/NineTailsFlip/r9) | News: RSS and Atom feeds with its own reader (no permissions to grant) |
| [Setup](https://github.com/NineTailsFlip/setup9) | The first-time setup, in place of LineageSetupWizard: language, Wi-Fi, K9's layouts, date and time, PIN, and the look of every Nine app |
| [Lock](https://github.com/NineTailsFlip/lock9) | The lock screen in the Nine look, over the keyguard (which stays the security boundary): it checks the PIN itself and SystemUI finishes the keyguard on its signal (patch `0006`); whatever would show the stock keyguard or bouncer shows it instead (`0009`, `0014`) |
| [Settings](https://github.com/NineTailsFlip/settings9) | The phone's settings in the Nine look; it answers `android.settings.*` above the stock Settings app, which stays, without its icon, for the system's own dialogs and the pages not ported yet. Also the status bar, always shown, with new notifications on its line in place of SystemUI's pop-ups (`ro.config.thor2_statusbar`, patch `0011`), the notification shade and quick settings (`ro.config.thor2_shade`, patch `0010`), the volume panel (`ro.config.thor2_volume`, patch `0018`), the power menu (`ro.config.thor2_power_menu`, patch `0016`), text toasts (`ro.config.thor2_toasts`, patch `0017`), the low-battery warning, and the updates of the other Nine apps, installed without a confirmation (`INSTALL_PACKAGES`) |

`apps/fetch.py` downloads each app's latest GitHub release into `apps/prebuilt/` (git-ignored)
and checks it against the release's `update.json`. For TG9 it takes the `arm64-v8a` APK. The
APKs keep their release signature (`presigned`), so the preinstalled copies update from GitHub
like any installed copy: Settings installs their updates without asking the user
(`INSTALL_PACKAGES`, through nine-core's `NineUpdates`) - all but Setup, Settings and Lock, which the build re-signs
with the platform key as privileged apps (they set the system's language, time, Wi-Fi, lock and
the rest; `privapp-permissions-nine-setup.xml`, `-nine-settings.xml` and `-nine-lock.xml` list what they may), so they update only with the image. Run `fetch.py` before building; the
build fails without the APKs.

## Building

1. Add the repository to your local manifest, e.g. `.repo/local_manifests/thor2.xml`:

   ```xml
   <?xml version="1.0" encoding="UTF-8"?>
   <manifest>
     <remote name="kloploid" fetch="https://github.com/kloploid/" />
     <project path="vendor/thor2" name="android_vendor_thor2" remote="kloploid" revision="main" />
   </manifest>
   ```

2. Inherit `thor2.mk` from a makefile your GSI target already includes:

   ```make
   $(call inherit-product-if-exists, vendor/thor2/thor2.mk)
   ```

   The original build pulled it in from `vendor/lineage-priv/keys/keys.mk`, which every signed
   LineageOS build includes.

3. Apply the patches after every `repo sync`, because syncing drops them. The script skips
   patches that are already applied. Then fetch the apps:

   ```bash
   vendor/thor2/patches/apply.sh .
   vendor/thor2/apps/fetch.py
   ```

4. Build:

   ```bash
   source build/envsetup.sh
   lunch lineage_arm64_bvN4-bp4a-userdebug
   m
   ```

## Flashing

The order that works on thor2 (active slot `b`):

1. Boot to fastbootd: `adb reboot fastboot`.
2. If `super` has no room for the system image, delete the stock `product_b` (and any leftover
   `*-cow` partitions): `fastboot delete-logical-partition product_b`. The GSI has its own
   `/product` inside system, and its `skip_mount.cfg` skips mounting the partition.
3. Flash the 64-bit vendor: `fastboot flash vendor vendor_stage9.img` (the stock 32-bit vendor
   can't run an arm64 GSI). It carries another phone's proprietary GPU libraries, so it isn't in
   this repository. Stage 3 is stage 2 with one change to the vendor's SELinux policy:
   `system_app` joins `hal_presentation_client` next to `system_server`, so ThorSubScreen may
   talk to the outer screen's HAL; on stage 2 the outer screen stays dark. Stage 5 adds what
   calls need to stage 3 (see [Calls](#calls)). Stage 6 adds two SELinux fixes to stage 5 (see
   [Vendor stage 6](#vendor-stage-6)), stage 7 a lighter CPU policy (see
   [Vendor stage 7](#vendor-stage-7)), stages 8 and 9 try to keep its speed cap (see
   [Vendor stage 8](#vendor-stage-8) and [Vendor stage 9](#vendor-stage-9)). To update only the
   vendor, no wipe is needed: `adb reboot fastboot`, `fastboot flash vendor vendor_stage9.img`,
   `fastboot reboot`.
4. Flash the system: `fastboot flash system <image>`.
5. Reboot to the bootloader (`fastboot reboot bootloader`), then disable verification and wipe
   there — fastbootd on this phone has no Fastboot HAL, so `-w` doesn't work in it:
   ```bash
   fastboot --disable-verity --disable-verification flash vbmeta vbmeta_b.img   # the phone's own vbmeta, from a backup
   fastboot -w
   fastboot reboot
   ```

### Calls

Stock kept MediaTek's ImsService in `system_ext`, which the GSI replaces. Without it there is no
VoLTE, and Elisa (EE) doesn't fall back to 2G for calls: a call stays at "Dialing" for a minute
and ends with `CM_SER_UNAVAILABLE`. Vendor stage 5 adds phh's (TrebleDroid's) port of it, and a
fix for the call screen:

- `/vendor/priv-app/ImsService/ImsService.apk`: `https://treble.phh.me/stable/ims-mtk-s.apk`
  (SHA-256 `026795ae…69a3c4f1`, for an Android 12 vendor with `mtkradioex@3.0`), re-signed with
  this build's platform key. It runs as `android.uid.phone`, and Android 16 lets only a
  preinstalled app join that uid, so `adb install` is refused. SELinux label `vendor_app_file`.
- `/vendor/etc/permissions/privapp-permissions-thor2-ims.xml`: its privileged permissions.
- `/vendor/overlay/Thor2TelecomOverlay/Thor2TelecomOverlay.apk` (`org.thor2.overlay.telecom`,
  static, platform-signed): Telecom's `incall_default_class` is `life.furrer.p9.call.P9InCallService`.
  P9 is both the system dialer (`config_defaultDialer`) and the default one, and then Telecom
  binds the system dialer's class, `com.android.incallui.InCallServiceImpl` by default. P9 has
  no such class, so calls went through with no call screen.

Stage 4 is the same without the overlay. `tools/build_vendor_stage5.sh` in the build repository
(thor2-build, private) makes stage 5 from stage 3. phh's `mtkims_telephony` overlay, already on, points
telephony at the ImsService. Then, once per install, in the Treble app (`me.phh.treble.app`) →
IMS features:

1. **Create IMS APN**: adds "PHH IMS" (`ims`) for the SIM's operator.
2. **Force the presence of 4G Calling setting**: sets `persist.dbg.volte_avail_ovr=1`, because
   AOSP's carrier config has no entry for Elisa and says VoLTE isn't available. Shell can't set
   this property.
3. Reboot. IMS registers over LTE (`getImsRegistrationTechnology = 0`).

### Vendor stage 6

Stage 5 plus two changes to the vendor's SELinux policy (`vendor_sepolicy.cil`,
`vendor_file_contexts`), made by `tools/build_vendor_stage6.py` in thor2-build:

- `/dev/hall_gpio`, the lid's Hall sensor, gets its own type `thor2_hall_device` (it was plain
  `device`), and `system_app` may open and read it, with one ioctl: `0x80044801`
  (`_IOR('H', 1, int)`, what ThorSubScreen's `readHall()` calls). Without it ThorSubScreen
  logs `hall: open failed: EACCES` and knows the lid only from the lid's key events.
- Four wakeup sources under platform devices (`gpio-keys`, `10238000.gce_mbox`, the USB-C
  controller `3-0047`, the `sd7601` charger `5-006b`) are labelled `sysfs_wakeup`, so
  `system_suspend` can read their stats for batterystats.

The image's policy was compiled with this build's platform policy the way init compiles it
(`tools/check_vendor_sepolicy.sh`): init compiles the cil at boot, since stage 3 has no
`precompiled_sepolicy`, so a policy that doesn't compile would be a boot loop. If stage 6 still
doesn't boot, flash `vendor_stage5.img` back.

### Vendor stage 7

Stage 6 plus a lighter CPU policy for light apps, made by `tools/build_vendor_stage7.py` in
thor2-build. Over ~9 hours awake, cluster 0 (cpus 0–3, 0.9–2.2 GHz) spent 6% of the time at
2.2 GHz and 17% above 1.75 GHz, mostly in the power HAL's boosts.

- MediaTek's power HAL boosts (`/etc/powerscntbl.xml`): an app launch, an activity or package
  switch, a process start, a rotation and an install pinned both clusters and the DRAM to their
  top speed and top-app's `uclamp.min` to 100. Now they ask for at least 1.35 GHz on cluster 0
  and 1.11 GHz on cluster 1, leave the DRAM to its governor, set `uclamp.min` to 50, and rotation
  has no sched boost.
- `/etc/init/thor2_power.rc`, once booted: cluster 0 at most 1.8 GHz (the five speeds above need
  the highest voltages), and `system-background` on cpus 4–7 like `background`. Only
  `mtk_hal_power` could write cpufreq files, so the vendor's policy now lets `vendor_init` open
  and write `sysfs_devices_system_cpu` files.

Checked the same way as stage 6. If it doesn't boot, flash `vendor_stage6.img` back.

### Vendor stage 8

Stage 7 plus the cluster 0 cap where the power HAL keeps it, made by
`tools/build_vendor_stage8.py` in thor2-build. Stage 7's rc writes `scaling_max_freq` once, but
the power HAL writes that file itself whenever a boost starts or ends, and an unset maximum
becomes the cluster's top speed (2.2 GHz): measured on stage 7, cluster 0 still reached 2.2 GHz
under load. Stage 8 adds `PERF_RES_CPUFREQ_MAX_CLUSTER_0` to `/etc/powercontable.xml` with
1803000 as its default and highest value, so a released boost puts the cap back. Only that file
changes; if the cap doesn't hold or the power HAL misbehaves, flash `vendor_stage7.img` back.

On the phone stage 8 didn't hold the cap either: cluster 0 ran at 2.2 GHz under load even with
no app-launch boost.

### Vendor stage 9

Stage 8 plus the cluster 0 cap as PPM's hard user limit, made by `tools/build_vendor_stage9.py`
in thor2-build. MediaTek's CPU limits go through PPM (`/proc/ppm`); its hard user limit is the
ceiling of every other one, and libpowerhal reads it when it starts (its `hard_freq`).
`thor2_power.rc` writes `-1 1803000 -1 -1` ("min max" per cluster, -1 for none) to
`/proc/ppm/policy/hard_userlimit_cpu_freq` on early-boot, before the power HAL starts, and again
once booted. The vendor's policy lets `vendor_init` write `proc_ppm` (open, write); the image's
policy is compiled with the platform's before it gets its name. If the cap still doesn't hold,
stage 8 differs only in the rc and that rule.

If the phone ends up in a boot loop, the MediaTek Preloader can put it in fastboot without keys:
answer its `READY` on the USB serial port with `FASTBOOT`.

Don't use `adb root` on this build: it drops USB until the next restart.

## Patches

| Repository | Patch | What it does |
|---|---|---|
| `frameworks/base` | `0001` PhoneWindowManager: forward SOS/volume keys to thor2 | Hands the SOS and volume keys to the external-screen app |
| | `0002` PhoneWindowManager: thor2 keypad keys, lid and home long press | Handles the keypad keys, the lid (Hall sensor) and a long press on Home |
| | `0003` ViewGroup: let D-pad focus reach touchscreenBlocksFocus groups | Toolbars that block focus in touch mode become reachable with the D-pad, when `ro.config.thor2_keypad_focus` is set |
| | `0004` PhoneFallbackEventHandler: pass camera and call keys through | Camera and Call reach apps instead of being taken by the system |
| | `0005` PhoneWindowManager: open the launcher's own recents screen | The Recents key starts the activity `ro.config.thor2_recents` names (L9's), since SystemUI has no Quickstep to show them |
| | `0006` SystemUI: let the thor2 lock screen app dismiss the keyguard | KeyguardViewMediator finishes the keyguard on `org.thor2.keyguard.action.UNLOCK` from an app holding `ACCESS_KEYGUARD_SECURE_STORAGE` (signature-only): Lock, after it checked the PIN |
| | `0007` PhoneWindowManager: Home does nothing on the thor2 lock screen | With `ro.config.thor2_lockscreen`'s app focused over the keyguard, Home is ignored instead of uncovering the stock keyguard |
| | `0008` thor2: long-press Menu opens recents again | Android 16's `KeyGestureController` passed Menu straight to the app, so Lineage's long-press action (`config_longPressOnMenuBehavior`) never ran; it now reaches `PhoneWindowManager`. On the lock screen Menu stays with the app and recents don't open |
| | `0009` thor2: every way back to the keyguard leads to the lock screen app | When the keyguard is uncovered with the screen on (Home over the secure camera, an app over it finishing), SystemUI starts Lock again; when an app over the keyguard asks to dismiss it, Lock takes the PIN instead of the bouncer and its unlock answers the request. Home over such an app starts Lock, which goes home once unlocked. Lock itself asking (a pattern or password) still gets the stock bouncer |
| | `0010` thor2: the notification shade opens the Nine shade screen | `expandNotificationsPanel`, `togglePanel` (long press Home) and `expandSettingsPanel` start the activity `ro.config.thor2_shade` names (Settings' shade) instead of SystemUI's panel; nothing opens while locked |
| | `0011` thor2: the status bar is an app's, always shown; SystemUI's panel never opens | The status bar is always shown (`InsetsPolicy`: no app hides it, every app's content stays below it); the system binds `ro.config.thor2_statusbar` (Settings' bar) after SystemUI and keeps it bound; with `ro.config.thor2_shade`, SystemUI's panel and quick settings are always disabled, so a swipe on the touchscreen doesn't open the stock shade either |
| | `0012` thor2: long press Home opens the Nine shade again | With SystemUI's panel disabled (`0011`), `togglePanel` and `expandNotificationsPanel` stopped before the Nine shade (`0010`), so long press Home opened nothing; the Nine shade now comes before that check |
| | `0013` thor2: with the lid closed, apps don't turn the main screen on | `PowerManagerService` skips an app's wake-up (`WAKE_REASON_APPLICATION`: an activity's `turnScreenOn`, `ACQUIRE_CAUSES_WAKEUP`) of the main display while `Settings.Global` `thor2_lid_closed` is 1, which ThorSubScreen writes from the Hall sensor. An alarm or a call then shows on the outer screen and its keys reach ThorSubScreen; the lid, the keys and the power button still wake the phone |
| | `0014` thor2: no way left to the stock keyguard or bouncer | Lock (`ro.config.thor2_lockscreen`) is started by SystemUI as the keyguard goes up, when the keyguard is uncovered with the screen off too (an app started over Lock while the screen was off), and on waking to an uncovered keyguard. `StatusBarKeyguardViewManager` shows Lock in place of its bouncer (`showPrimaryBouncer`, `dismissWithAction`: a confirm or Menu key on the stock keyguard, an action that needs the unlock, which then runs once the keyguard is gone) unless Lock itself asked for it (a pattern or a password), and no longer puts the full-screen SIM PIN bouncer over Lock on every wake (Lock takes the SIM PIN and PUK). The unlock broadcast (`0006`) is taken once while the keyguard is already going |
| | `0015` thor2: SystemUI leaves out the startables named in an overlay | `SystemUIApplicationImpl` drops the CoreStartables listed in `config_thor2DisabledStartables` (empty by default, filled in by `Thor2SystemUIOverlay`) before starting the rest, so they're never created; a startable that depends on a left-out one is left out too |
| | `0016` thor2: the power menu is an app's screen | With `ro.config.thor2_power_menu` naming an activity, `showGlobalActions` (holding the power or red key) starts it in place of SystemUI's dialog; without the property, or if it can't start, SystemUI's dialog shows as before |
| | `0017` thor2: text toasts are an app's | With `ro.config.thor2_toasts` naming a package, text toasts go to it as broadcasts only a holder of `STATUS_BAR_SERVICE` may send (`org.thor2.toast.action.SHOW`/`HIDE`) in place of SystemUI's ToastUI, which the overlay leaves out; NotificationManagerService still queues and times them, and the toast's callbacks are called from system_server |
| | `0018` thor2: SettingsLib leaves the volume controller to the app holding it | SettingsLib's `AudioRepositoryImpl`, created at every SystemUI start, sets itself as the volume controller even with SystemUI's volume UI off; with `ro.config.thor2_volume` set it doesn't, so Settings' volume panel keeps it |
| `packages/apps/Launcher3` | `0001` keypad navigation for thor2 flip phone | Moving around the launcher with the keypad (kept for builds that still include Launcher3; this image uses L9) |

`patches/apply.sh` applies them with `git am`, skipping any already applied, so it's safe to re-run.

## Related repositories

- **[ThorSubScreen](https://github.com/kloploid/android_packages_apps_ThorSubScreen)**
  (`packages/apps/ThorSubScreen`): the external screen, F1–F3, Camera and SOS, and a cursor.
  `thor2.mk` lists it in `PRODUCT_PACKAGES`; without it, F1–F3, Camera and SOS have nothing to go to.
- **[NineTailsFlip](https://github.com/NineTailsFlip)**: the apps `apps/` builds in.

## Contributing

Issues and pull requests are welcome. Say which LineageOS version and GSI target you build, and
include a `logcat` for anything that misbehaves on the phone.

## Credits

- [LineageOS](https://lineageos.org) and the Android Open Source Project.
- [MisterZtr](https://github.com/MisterZtr), for the LineageOS 23.2 GSI manifest and patches.
- [TrebleDroid](https://github.com/TrebleDroid) and phh, for making GSIs work on devices like this one.

## License

No license file yet. `keychars/mtk-kpd.kcm` is derived from AOSP's `Generic.kcm` and stays
under the [Apache License 2.0](https://www.apache.org/licenses/LICENSE-2.0), as its header says.
