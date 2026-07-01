# Why this exists: RK3326, the RK817 PMIC, and the "no RTC" myth

A lot of people in the RK3326/RK3566 handheld scene believe boards like the
Powkiddy V10 simply don't have a real-time clock. That's not quite true —
here's what's actually going on, and the sources backing each claim.

## 1. The RK817 PMIC does have a hardware RTC

Rockchip's own product roadmap lists the **RK817-1** as the recommended PMIC
pairing for the **RK3326** and **PX30** SoCs. The RK817 datasheet describes a
built-in real-time clock block with second/minute/hour/day/month/year
tracking, alarm wake-up, and time calibration, driven by an external
32.768 kHz crystal.

If the external crystal isn't populated on a given board (a common
cost-cutting move), the RK817 falls back to an internal RC oscillator — the
RTC still technically works, but drifts far more than a crystal-based one
would.

Sources:
- Rockchip 2019 processor roadmap PDF (SoC-to-PMIC pairing table)
- Rockchip RK817 datasheet v1.01

## 2. Why it looks like there's no RTC

Two things compound to hide the RTC from the average user:

- **No Wi-Fi chip.** Devices like the V10, RG351P, RG351MP, and the RGB10
  don't ship with built-in Wi-Fi. Most Linux distros for these boards expect
  a first-time NTP sync (over Wi-Fi) to seed the hardware clock. If that
  never happens, the RTC just sits at whatever value it powered on with.
- **`fake-hwclock` runs unconditionally at boot.** This package is designed
  as a fallback for boards with *no* hardware clock at all — it saves the
  system time to a plain file at shutdown and restores it at the next boot.
  On a generic image not specifically tuned per-device, it tends to run
  early in the boot sequence regardless of whether a real RTC is present,
  and will happily overwrite whatever the RK817 has with the static value
  baked into the SD card image at build time.

The net effect: the console appears to always boot into the same fixed date,
which looks exactly like "no RTC hardware" from the user's perspective, even
though the chip underneath is fully capable.

## 3. How the fix works

`hwclock -w` writes the current system time into the RTC's registers over
I2C. Once that's done, the RK817's own crystal (assuming it's populated)
keeps counting accurately using the console's main battery, independent of
Linux, `fake-hwclock`, or anything else — which is why the time stays correct
even after being fully powered off for days.

Running `fake-hwclock save` right after is just a belt-and-suspenders move,
in case a given unit is missing the crystal or the RTC write silently fails
for some other reason.

## 4. Further reading

- Rockchip RK817 datasheet: https://rockchip.fr/RK817%20datasheet%20V1.01.pdf
- `fake-hwclock` manpage (Debian): explains its save/restore-on-shutdown
  design and that it's meant as a crude approximation, not a replacement for
  a real RTC or NTP.
- ArkOS wiki / dArkOS repo: device support lists confirming the V10 shares
  firmware with the RGB10, and which RK3326 devices lack built-in Wi-Fi.
