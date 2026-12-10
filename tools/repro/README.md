# Engine issue reproductions (Godot 4.7.2)

Minimal, project-independent Godot projects for the engine messages seen in the headless test runs. None of them uses project code. `.gdignore` keeps the main project from importing them.

Run all three cases: `tools/repro/run.sh` (set `GODOT=` to use another binary, `N=` for repeats).

| Folder | What it shows | Result on 4.7.2 (macOS, headless) |
|---|---|---|
| `dummy_texture_race/` | Textures created on worker threads, with or without the main thread, under the headless dummy renderer | `ERROR: Parameter "t" is null` at `texture_2d_initialize` (dummy `texture_storage.h:85`) and `DummyTexture` RID leaked at exit in every run. The main thread alone: never. |
| `threaded_preload_token/` | Threaded load of a script whose constant `preload()`s another resource | `1 ObjectDB instance was leaked at exit` (an internal `LoadToken`) in every run. A plain `load()`, or a script without a preload: never. |
| `control_growth/` | Controls that enter and leave the tree, freed every time | Static memory grows in doubling steps, about 30–40 B per Control ever created; plain `Node`: 0 |

Analysis, impact and mitigation: [docs/PHASE_4_0_PERFORMANCE_REPORT.md](../../docs/PHASE_4_0_PERFORMANCE_REPORT.md).
