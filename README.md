# Nspire apps

Games and tools for the TI-Nspire CX and CX II. They run on the calculator as it is: no Ndless, no extra hardware, no internet.

**[Send them to your calculator from the Upload hub](https://ottercadgh.github.io/upload/)**, or download a `.tns` file below and copy it over yourself.

| | App | What it is |
|---|---|---|
| <img src="apps/Units/height.png" width="170" alt=""> | **[Units](apps/Units)** | Type any measurement and see it in everything else at once. |
| <img src="apps/Cast/fight.png" width="170" alt=""> | **[Cast](apps/Cast)** | A fishing game with 24 fish and four places to find them. |
| <img src="apps/Putt/windmill.png" width="170" alt=""> | **[Putt](apps/Putt)** | 18 holes of minigolf for one to four players. |
| <img src="apps/Pocket_Pet/home.png" width="170" alt=""> | **[Pocket Pet](apps/Pocket_Pet)** | Raise one of six animals. |
| <img src="apps/Hot_Seat/dots.png" width="170" alt=""> | **[Hot Seat](apps/Hot_Seat)** | Five two player games on one calculator. |
| <img src="apps/Fate/dice.png" width="170" alt=""> | **[Fate](apps/Fate)** | Let the calculator decide. |
| <img src="apps/Circuits/led.png" width="170" alt=""> | **[Circuits](apps/Circuits)** | Build a circuit, power it, see what happens. |
| <img src="apps/Shop/metric.png" width="170" alt=""> | **[Shop](apps/Shop)** | The numbers you look up while making things. |
| <img src="apps/Cram/flip.png" width="170" alt=""> | **[Cram](apps/Cram)** | Flashcards that bring back the ones you miss. |

## Good to know

- Made for calculator software 4.5 or newer, on the CX, CX CAS, CX II and CX II CAS.
- Progress is saved inside the app's own document. Choose Yes when the calculator asks to save.
- So far they have been tested in a simulator, not on every real calculator. If something is slow or looks off on yours, open an issue or tell us on [Discord](https://discord.gg/bBMqzaBu6B).
- Do not use them on an exam.

## Build and test

Each app is `src/core.lua` (menus, drawing, saving) plus one file of its own.

```
pip install lupa pillow pint
python3 test/run_tests.py          # plays every app in a simulator
python3 build.py path/to/luna      # makes the .tns files, needs Luna
```

[Luna](https://github.com/ndless-nspire/Luna) is by the Ndless team. The `.lua` files can also be pasted into the script editor in TI's own software.

Want Wi-Fi apps too? See [nternet-Link](https://github.com/nspired-Hackers/nternet-Link).

MIT license. Made by OtterCAD. Not affiliated with or endorsed by Texas Instruments. TI-Nspire is a trademark of Texas Instruments.
