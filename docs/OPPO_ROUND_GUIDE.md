# One round on the OPPO (QA app), step by step

For whoever runs the automated device checks. Written 2026-12-21. The phone is an OPPO CPH1933, Android 11, 1600 × 720. Everything runs in the QA
app `dev.internal.leveldevil2.qa`; the main app `dev.internal.leveldevil2.debug` and its save are never written to.

## 1. adb: USB first, then Wi-Fi

adb over Wi-Fi (`tcpip` mode) ends with every reboot of the phone. While it is off the phone answers a ping but refuses port 5555.

1. Unlock the phone and plug it into the Mac with a data cable (a charge-only cable shows nothing in `adb devices`).
2. On the phone: choose "Transfer files"; accept "Allow USB debugging?" (tick "Always allow"). If the question does not come: Settings → Additional
   settings → Developer options → USB debugging on.
3. On the Mac: `python3 -I tools/android/qa_app.py wifi`. It finds the phone on USB, switches it to port 5555, reads its Wi-Fi address,
   connects and prints the `export ANDROID_SERIAL=…` line. The cable may then go.

| `qa_app.py wifi` says | Do |
|---|---|
| no phone on USB | cable, "Transfer files", USB debugging |
| state `unauthorized` | accept the question on the phone |
| no Wi-Fi address | join the network of the Mac |
| no answer on the address | other network, or the access point keeps devices apart |

Do not run Godot while a device round is going: it restarts the adb server.

## 2. Save safety, before every new APK

| Step | Command | Must say |
|---|---|---|
| 1. Logic | `python3 tools/android/test_qa_app.py` | `OK` (9 tests, no phone needed) |
| 2. This phone, made-up data | `qa_app.py selftest-save` | `save self-test: PASS` |
| 3. Install | `qa_app.py install` | "copied and checked", then "all … unchanged" or "restored … all equal to the copy" |

- Step 2 uses an empty app of its own (`dev.internal.leveldevil2.saveprobe`) and removes it. It writes made-up saves, installs over them with the
  same key and with another key (the case that cost a QA save on 2026-12-21), damages them on purpose and restores them. **On FAIL: no install.**
- Step 3 stops before the install when the QA saves cannot be read or a copy differs by one byte. Copies: `~/qaplay-runs/qa_save_backup_<time>/`
  with `SHA256SUMS`; by hand: `qa_app.py backup`, `qa_app.py restore FOLDER`.
- The main app is only watched: its install times and whether Android can still find its APK must be the same before and after.

## 3. The round

```
python3 -I tools/android/qa_app.py build
python3 -I tools/android/qa_app.py selftest-save && python3 -I tools/android/qa_app.py install
python3 -I tools/android/device_qa.py all NAME 21-25 1-20
```

| Part | What it does | Pass |
|---|---|---|
| play | the bot plays the ranges in step with the game; PSS and battery temperature every 15 s | every stage clear, 0 deaths, no script error, ≥ 56.9 fps (the lowest stage of Batch 03 and 04) |
| restart | 20 restarts by touch in 024·3, 026·5, 027·5 | same picture at the start (SSIM), PSS flat |
| pause | Home for 4 s and back in 022·3, 024·1, 026·4, 027·4, 027·5 | comes back paused, nothing moves, goes on after Resume |
| shots | every stage of the first range at rest | looked at by eye: no hidden trap shows |
| film | 40 screens in a row (≈ 3 per second) in 027·4 and 027·5; the phone has no `screenrecord` | the room moves a few px and comes back, the HUD stands still |

`device_qa.py report NAME` prints the tables again. Results stay in `~/qaplay-runs/NAME/` (local only). `all` leaves out
the stages that are not in the first range.

First full round: 2026-12-21 (about 38 min for 21–27 and 1–20). The phone is not to be touched meanwhile. 005·1 lasts 2.6 s, so its two start
frames alone put it at 56.5–57.2 fps: a "(low)" there is not a regression.

## 4. When the main app has lost its APK (2026-12-21)

Sign: the icon is gone, `pm path dev.internal.leveldevil2.debug` says nothing, `pm list packages -u` still lists it, and its data folder is there.
The save cannot be copied first: the installed build is not debuggable. **Only with the owner's word:**

1. Do not uninstall, clear or restart anything.
2. Rehearse on the probe app: remove its APK but keep its data (`pm uninstall -k`), install it again, compare the data.
3. Push the same APK, compare its hash on the phone, then `pm install -r --user 0 <file>` once. The build that was on the phone is
   `build/level-devil-2-b02-release-signed.apk` (2026-12-16 12:01; same version code, certificate hash `7b27112c` as in Android's record).
4. Look at the map only: tap a level node to open its card (best time). Never tap the gold button, PLAY or a chest, and stay out of Settings (Reset
   Progress is there). Then the owner checks the progress. Any error in step 3: stop; do not try `uninstall`.

Done once, 2026-12-21 14:17–14:23: the rehearsal passed, the install took 15.6 s, the data folder and signature stayed the same, the system process
did not restart, and the progress was there. `lastUpdateTime` keeps the APK's old date, so it does not show such an install; the file date in
`/data/app/…/base.apk` does.
