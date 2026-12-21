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
| 1. Logic | `python3 tools/android/test_qa_app.py` | `OK` (7 tests, no phone needed) |
| 2. This phone, made-up data | `qa_app.py selftest-save` | `save self-test: PASS` |
| 3. Install | `qa_app.py install` | "copied and checked", then "all … unchanged" or "restored … all equal to the copy" |

- Step 2 uses an empty app of its own (`dev.internal.leveldevil2.saveprobe`) and removes it. It writes made-up saves, installs over them with the
  same key and with another key (the case that cost a QA save on 2026-12-21), damages them on purpose and restores them. **On FAIL: no install.**
- Step 3 stops before the install when the QA saves cannot be read or a copy differs by one byte. Copies: `~/qaplay-runs/qa_save_backup_<time>/`
  with `SHA256SUMS`; by hand: `qa_app.py backup`, `qa_app.py restore FOLDER`.
- The main app is only watched: its install times (from the package manager) must be the same before and after.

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
| film | 027·4 and 027·5 recorded for 8 s | is the trembling visible? |

`device_qa.py report NAME` prints the tables again. Results stay in `~/qaplay-runs/NAME/` (local only). `all` leaves out
the stages that are not in the first range.

`device_qa.py` itself has not run on a phone yet (written while the phone was off adb): watch the first round.
