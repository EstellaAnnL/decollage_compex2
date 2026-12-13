# DECOLLAGE on building façades

This folder is the original DECOLLAGE repository
(https://github.com/qiminchen/DECOLLAGE, commit `c74f8a2`, MIT licence, `LICENSE` unchanged)
with three additions: façade data in the original data layout, a few marked changes to the original
code, and a `facade/` folder holding everything else. The original README, kept as `README_original.md`, describes the
original method. The original 16 → 256 setting is used.

## Workflow

Open this folder (`decollage_compex2/`) in VS Code and use its terminal. Every step runs from here:

| Step | Command | What it does | Where to look |
|---|---|---|---|
| 1 | `bash facade/run.sh setup` | creates `.venv` and installs `facade/requirements.txt`, then runs the original `python setup.py build_ext --inplace` (builds `cutils`). Run once. | `facade/preview/setup.html` |
| 2 | `bash facade/run.sh data` | generates the 14 buildings × 5 variants into `facade/cases/` (all with **one identical mass**; see "The dataset" below), then exports them to `data/facade/`, `data/facade_test/` and `splits/` | `facade/preview/data.html` |
| 3 | `bash facade/run.sh show B006_mixAB` | opens a case in an interactive 3D window (also `B006` or `facade/examples/my_building.json`) | the window |
| 4 | `bash facade/run.sh check` | 1 epoch on 3 styles with 64 augmentations (about 7 min of preprocessing first). Checks that the losses are finite and a checkpoint is saved. | `facade/preview/check.html`, `samples/check/` |
| 5 | `bash facade/run.sh train` | the original training command (`EPOCHS=20` by default) | `facade/preview/train.html`, `checkpoint/style_seg_facade_30_ae/` |
| 6 | `bash facade/run.sh test` | the original `--test`, plus `--assign` to give zone A and zone B their styles, and the swap | `samples/test/<shape>/` |
| 7 | `bash facade/run.sh evaluate` | maps every output back onto its façade case, composites it, measures it, writes 3D viewers and runs the checks | **`facade/results/performance.html`** (sun on windows and outdoor space: before vs designed vs model), `facade/results/index.html`, `facade/validation/report.md`, `facade/preview/evaluate.html` |
| – | `bash facade/run.sh notebooks` | rewrites `facade/notebooks/`: every `.py` file as a notebook, one cell per function or method with a note on what it does. For reading only; the program runs from the `.py` files. | `facade/notebooks/README.md` |

Training and testing run on the CPU by default (see the device row under "Changes to the original code"). Each step prints the exact command it runs, saves its log to `facade/logs/<step>.log`, and opens a
summary page (`PREVIEW_OPEN=0` only prints). `bash facade/run.sh preview <step>` shows that page again.

Steps 5 and 6 run the original commands. You can also type them yourself:

```bash
.venv/bin/python main.py --data_style style_seg_facade_30 --data_content dummy --data_dir ./data/facade/ --alpha 0.5 --beta 10.0 --input_size 16 --output_size 256 --train --epoch 20 --sample_dir samples/train
```
```bash
.venv/bin/python main.py --data_style style_seg_facade_30 --data_content dummy --data_dir ./data/facade/ --input_size 16 --output_size 256 --test --checkpoint_model style_seg_facade_30_ae/IM_AE.model-20.pth --sample_dir samples/test --assign "A=facade_B000_balcony,B=facade_B000_loggia;A=facade_B000_loggia,B=facade_B000_balcony"
```

To test with other exemplars, set `BAL=` and `LOG=` to any names in `splits/style_seg_facade_30.txt`, for
example `BAL=facade_B004_balcony bash facade/run.sh test`. `CK=` picks a checkpoint other than the newest.

## Time and memory: read before step 4

**Training does not fit on this Mac (16 GB).** Measured here, on the CPU, with the facade data:

| DECOLLAGE voxel | Output crop of one building | Memory of the first training steps |
|---|---|---|
| 0.05 m (the export used, as in the original 16 -> 256) | about 224 x 208 x 268 | **36 GB and still rising** after 30 min (the Mac swapped to disk and almost stopped) |
| 0.10 m (a quarter of the detail per metre; measurement only, not used) | about 160 x 208 x 144 | passed 13 GB within the first minute; the measurement was stopped there |

The original trains on a CUDA GPU (`environment.yml`). The memory is in the network at full resolution, not in
the data, so fewer augmentations do not help with it. Train on a machine with **at least 48 GB** of GPU memory
(or unified memory). `run.sh check` and `run.sh train` stop with this message on a Mac with less;
`FORCE=1` runs them anyway.

On such a machine, preprocessing for the full run first builds 2,560 augmented copies of the 30 styles: about
6 s and 3.9 MB each, so roughly 4 hours and 10 GB before the first epoch. To shorten it:

```bash
FACADE_NUM_AUGMENTATION=512 bash facade/run.sh train
```

Write down the number you used with the results. `data`, `show`, `test` on a trained checkpoint, `evaluate`
and `notebooks` all run fine on this Mac.

## Folder layout

```
decollage_compex2/
├── README.md                                          this project's README (folder map, pictures)
├── docs/images/                                       the README pictures (facade/toolkit/make_readme_images.py)
├── LICENSE  README_original.md  teaser.svg  environment.yml  original, unchanged (README renamed)
├── main.py *  modelAEPM.py *  modelAEP_GD.py  utils.py original (* = marked FACADE changes, below)
├── binvox_rw.py  binvox_rw_faster.py  cutils.pyx  setup.py
├── gui/                                               original, unchanged
├── splits/                                            original lists + facade lists (made by step 2)
├── data/facade/facade_<case>/                         training styles (made by step 2)
│     model_depth_fusion.binvox  segmentation_voxel.hdf5
├── data/facade_test/facade_<case>/                    test shapes, where the original --test looks
├── checkpoint/   samples/                             original output places (steps 4-6)
└── facade/
    ├── FACADE.md    this file
    ├── run.sh  facade.py  requirements.txt
    ├── toolkit/     case generator, exporter, ingest, metrics, solar, 3D explorer, validation
    ├── examples/    my_building.json: your own geometry
    └── cases/  results/  validation/  preview/  traces/  logs/  custom/  returned/   (made by the steps)
```

## The dataset: one mass, styles are façade + roof

Every building has the same mass: 9.6 m wide, 7.2 m deep, 4 storeys of 2.8 m (`MASS` in
`compex2/config.py`). What differs between buildings is only their **style**:

- **façade**: balcony projection and loggia recess (1.2, 1.4 or 1.6 m) in zones A and B, on storeys 1–3;
- **roof**: none, a 0.6 m parapet, or a canopy that projects over the façade by the balcony depth (types rotate B000 none, B001 parapet, B002 canopy, ...);
- orientation of the façade (used only by the sun measurements).

The five variants of a building: `flat` (the bare mass, no balconies, no roof feature: the model **input**),
`balcony`, `loggia`, `mixAB`, `mixBA` (with that building's roof feature). The edit region is zone A, zone B and a
roof zone (the 0.8 m band above the roof, over the footprint and out over the façade); everything else is the mass,
which every output keeps exactly. Running `data` on cases made by the older generator (different masses)
regenerates them automatically; a model trained on the old data must be trained again.

## The data, in the original format

| File | Contents |
|---|---|
| `splits/style_seg_facade_30.txt` | 30 styles: flat, balcony and loggia versions of the 10 training buildings |
| `splits/style_seg_facade_check.txt` | the 3 styles used by `check` |
| `data/facade/facade_<case>/model_depth_fusion.binvox` | the shape at 512³ (each 0.1 m case voxel = 4×4×4). The original loader turns it into 256³ (0.05 m), so the coarse input cell is 0.8 m |
| `.../segmentation_voxel.hdf5` | `segmentation`, 256³: part labels on solid cells. 1 = zone A, 2 = zone B, 3 = the rest: walls and roof (the roof feature is part of this style) |
| `data/facade_test/` | B006 and B011, the held-out buildings, each as flat, mixAB and mixBA |
| `data/facade/export.json` | which case each shape came from, its checksum, and the frame transform |

Names start with `facade_` because the original reads each shape's category from the part of the name
before the first `_`.

The frame: the case grid (x along the façade, y outward, z up) is turned into the original "y is up"
frame by a rotation (no mirror). It is then moved up by 0.8 m, because the original `get_voxel_bbox()`
treats coarse index 0 as "not set" and would cut off the ground-floor row.

`--data_content dummy` is the original usage: DECOLLAGE trains on the styles and their augmented copies.

The test reads the coarse shape of each test file, so there are two kinds of input. `evaluate` labels them `from_flat` and `from_mixAB` / `from_mixBA`:

- **flat**: the model must create the balconies and loggias from a flat coarse shape.
- **mixAB / mixBA**: the coarse shape already holds the blocks (the usual DECOLLAGE use), and the styles add the detail.

## Changes to the original code

Each change is marked `# FACADE:` in the code.

| File | Change | Why it is needed |
|---|---|---|
| `main.py` | sets `PYTORCH_ENABLE_MPS_FALLBACK=1` | on Apple silicon, the 3D ops MPS lacks (`max_pool3d`) then run on the CPU instead of stopping |
| `main.py` | new `--assign` option | the original `--test` uses fixed chair/table style ids for 4 parts; façades have 3 parts chosen by name |
| `modelAEPM.py` `SETTINGS` | adds `"facade"`: 3 parts, no combination, no rotation | the original reads the number of parts from this table and stops on an unknown category |
| `modelAEPM.py` `__init__` | picks the Apple-silicon GPU (`mps`) when there is no CUDA, unless `FACADE_DEVICE=cpu` | the original knows only CUDA or CPU. `run.sh` sets `FACADE_DEVICE=cpu` by default, because MPS keeps a compiled graph of 2–4 GB for every new input shape and every façade has its own crop shape: measured on this Mac, the driver memory reached 20 GB after 7 buildings and training stopped with "MPS backend out of memory". On the CPU the same step takes about 7 s (about 5 s on MPS) and memory stays at about 7.6 GB. `DEVICE=mps bash facade/run.sh check` still uses the GPU for the small check. |
| `modelAEPM.py` `__init__` | `num_augmentation` reads `FACADE_NUM_AUGMENTATION` (default 2560, as in the original) | allows a quick `check`, and a lighter run if memory is short |
| `modelAEPM.py` `test()` | skips hidden files such as `.DS_Store` and sorts the test folder | macOS puts `.DS_Store` in folders, and the original would try to open it as a shape |
| `modelAEPM.py` `test()` + new `facade_test_assign()` | with `--assign`: the styles go to part 1/2/3 by name, the mesh is written as in the original, and also `<name>.npz` (thresholded voxels + crop corner) | the original saves only meshes, which cannot be measured on the case grid |

Everything else is byte-identical to the original checkout. The validation step checks this.

## What `evaluate` measures

For every `samples/test/<shape>/<assignment>.npz`, `evaluate`:

1. reduces the 256 output to the 0.1 m case grid (2×2×2 blocks, occupied if at least 4 of 8 cells are), undoes the 0.8 m shift and the rotation;
2. ingests it against the case that matches the assignment: A = balcony, B = loggia gives `<building>_mixAB`; the swap gives `_mixBA`. The raw output is kept; the composite takes it only inside the edit region;
3. measures per zone: detected intervention, depth, floating parts, floor kept, spill, area proxies and solar access;
4. writes 3D viewers and `facade/validation/report.md`. It also checks that swapping the assignment swaps the result, comparing runs made from the same test input.

### The mass is kept exactly

The network decides every voxel inside its generator mask (the coarse building grown by 0.4 m, plus the edit
region), so its raw output can redraw walls and roof edges. The mass must stay as given, so outside the edit region
(zones A, B and the roof zone) the output is replaced by the input building:
in the composite `evaluate` measures. The performance page's "Mass changed outside zones" column says how
much the raw output strayed before that.

### Performance page (`facade/results/performance.html`)

One table per building: **Before** (flat), **Designed target** (the rule-based balcony/loggia version) and every
model output. Columns: hours of direct sun on the windows on 21 March, 21 June and 21 December (more in winter is
better, less in summer is better: less overheating and glare), usable outdoor floor area and its sun, interior floor
area, and a one-line reading. Sun is sampled hourly 7:00–17:00 at latitude 40° with no neighbouring buildings
(`compex2/config.py` `SOLAR`). This is solar access, not interior daylight or thermal comfort, which need rooms,
materials, weather and a validated simulation (for example Radiance / EnergyPlus).

## Checked before handing over

The checks were run in a throwaway copy, with no training.

- Step 2 exports 36 shapes in 22 s. The original `get_vox_from_binvox` and the `.hdf5` reader return exactly the exported grid and labels.
- The original `IM_AE` preprocessing loads the check split on `mps`: 3 parts, and every style has all 3 parts.
- One generator forward pass runs on `mps`. Its four levels have the expected sizes, and the finest level has the same size as the crop, which `evaluate` relies on.
- The time and memory figures above were measured.

Not yet checked: the training loop itself (that is what `check` is for), and the `--test --assign` run plus `evaluate` on its `.npz` files.

## The one check you do by hand

`browser_check_recorded` in the report stays "not run" until someone records an interactive browser
check of the result viewers (see the DECOR-GAN `facade/FACADE.md`). It is optional: the model rows do not depend on it.
