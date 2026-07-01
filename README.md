# AjusteRelogio (Clock Fixer for RK3326 ArkOS/dArkOS handhelds)

A tiny LÖVE2D + shell tool that lets you set the system date/time by hand on
retro handhelds that have **no Wi-Fi and no exposed date/time menu** — solving
the "my Pokémon / Animal Crossing save always resets to a fixed date" problem.

Built and tested on a **Powkiddy V10** (Rockchip RK3326) running ArkOS, but it
should work unmodified on any RK3326/RK3566 ArkOS or dArkOS device that ships
with a real-time clock chip but never gets it seeded (RGB10, RGB10S, RG351P,
RG351MP, RK2020, and clones thereof).

> Leia em português: veja a seção [🇧🇷 Português](#-português) no fim deste arquivo.

## The problem

Devices like the V10 don't ship with a Wi-Fi chip. ArkOS/dArkOS (and most
lightweight Linux images for these handhelds) rely on `fake-hwclock`, a
software fallback that stores the last known time in a file and restores it
at boot. That's meant to be a *fallback* for machines with no hardware clock
— but on these boards there usually **is** a hardware RTC (the RK817 PMIC
paired with the RK3326 has one built in). It just never gets an initial
correct value, because nothing on the device ever talks to an NTP server to
seed it.

The result: every boot, `fake-hwclock` loads whatever static date got baked
into the SD card image at build time, and the game clock is stuck on that day
forever — even though the RTC hardware is fully capable of keeping accurate
time on its own, battery and all.

## The fix

This tool gives you a controller-driven UI to set day/month/year/hour/minute
manually, then:

1. Writes the chosen time to `/tmp/new_time.txt`
2. `sudo date -s` — updates the running Linux system clock
3. `sudo hwclock -w` — writes that time into the **RK817 hardware RTC**
4. `sudo fake-hwclock save` — updates the static fallback file too, as a
   safety net

Steps 3 and 4 only need to be done **once**. After that, the RK817's own
32.768 kHz crystal keeps ticking correctly on battery power, even with the
console fully off for days.

## Installation

1. Copy the whole `AjusteRelogio/` folder and `AjusteRelogio.sh` into your
   Ports/Tools folder (e.g. `/roms/ports/` on ArkOS/dArkOS).
2. Make the script executable if your file manager doesn't preserve the bit:
   `chmod +x AjusteRelogio.sh`
3. Launch it from EmulationStation / the Ports menu like any other port.

**Requirements:** LÖVE2D 11.5 runtime (already bundled with PortMaster on
ArkOS/dArkOS) and `gptokeyb` for controller-to-keyboard mapping (also
bundled).

## Usage

- D-Pad / left stick: navigate fields, change values
- **A**: save and apply (writes to the RTC and exits)
- **B**: cancel and exit without changing anything

A log file (`log_powkiddy.txt`) is written next to the script for debugging,
since most of these consoles have no SSH/network access to check logs any
other way.

## Known limitations / ideas for contributions

- UI text is currently hardcoded in Portuguese (`main.lua`) — PRs for
  localization welcome.
- Year range is hardcoded to 2024–2099 in `main.lua`; trivial to widen.
- Only tested on a single V10 unit so far — reports from other RK3326/RK3566
  devices (RGB10, RG351P/MP, RK2020, R35S/R36S clones, etc.) are very welcome,
  via Issues.
- `sudo hwclock -w` assumes the board actually has a populated 32.768 kHz
  crystal on the RK817. If your unit skips it for cost reasons, the RTC will
  drift faster after being set (that's still a hardware limitation, not a
  bug in this tool).

## Background / why this exists

If you're curious about the actual root cause (RK817 PMIC, `fake-hwclock` vs.
real RTC, why "no RTC" is a myth for most of these boards), there's a
write-up in [`docs/why-this-exists.md`](docs/why-this-exists.md).

## License

MIT — see [LICENSE](LICENSE). Do whatever you want with it, credit is
appreciated but not required.

---

## 🇧🇷 Português

Ferramenta em LÖVE2D + shell script pra ajustar manualmente data/hora em
handhelds retro que não têm Wi-Fi nem menu de relógio — resolvendo o
problema de save de Pokémon/Animal Crossing sempre voltar pra uma data fixa.

Feito e testado num **Powkiddy V10** (Rockchip RK3326) rodando ArkOS, mas deve
funcionar sem alterações em qualquer dispositivo RK3326/RK3566 rodando ArkOS
ou dArkOS que tenha um RTC de hardware nunca inicializado (RGB10, RGB10S,
RG351P, RG351MP, RK2020 e clones).

**O problema:** esses consoles não têm Wi-Fi, então o `fake-hwclock` (que
deveria ser só um plano B pra máquinas sem RTC) acaba sendo a única fonte de
hora usada no boot — carregando sempre a data estática gravada na imagem do
cartão SD, mesmo que o chip RK817 tenha um relógio de hardware real e
funcional, só que nunca inicializado.

**A solução:** essa ferramenta te deixa ajustar a hora manualmente com o
controle, e então grava esse valor tanto no relógio de software quanto
fisicamente no chip RK817 (`hwclock -w`), além de atualizar o arquivo de
fallback do `fake-hwclock` por segurança. Depois disso, o cristal do RK817
mantém a hora certa sozinho, com bateria, mesmo com o console desligado por
dias.

Veja as seções em inglês acima para instruções de instalação e uso — o
processo é o mesmo independente do idioma da interface.
