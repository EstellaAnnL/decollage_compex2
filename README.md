# DECOLLAGE for building façades (CompEx2)

This repository adapts **DECOLLAGE** to 3D façade articulation. A coarse building is detailed part by part,
and you choose a style for each façade zone, for example balconies in zone A and loggias in zone B. The
building mass is left unchanged. Each result is then checked for how much direct sun reaches the windows and
outdoor spaces, compared with the plain building.

It is built on the original DECOLLAGE code by Qimin Chen et al.
([paper](https://arxiv.org/abs/2409.06129), [project page](https://qiminchen.github.io/decollage/), commit `c74f8a2`,
MIT licence in `LICENSE`). The original README is kept as [`README_original.md`](README_original.md). Its sister
repository, [decorgan_compex2](https://github.com/EstellaAnnL/decorgan_compex2), does the same with DECOR-GAN.

![The five variants of one building](docs/images/variants.png)

*One building (B001) in its five variants. Every building has the same mass, and only the façade and roof
change. `flat`, `balcony` and `loggia` of the training buildings are the styles DECOLLAGE learns from.*

---

## Contents

1. [The idea in four pictures](#the-idea-in-four-pictures)
2. [Quick start](#quick-start)
3. [Folder structure: what each file does](#folder-structure-what-each-file-does)
4. [What you get to look at](#what-you-get-to-look-at)
5. [Changes to the original DECOLLAGE code](#changes-to-the-original-decollage-code)
6. [Requirements and limits](#requirements-and-limits)

---

## The idea in four pictures

**1. One mass, many styles.** All 14 buildings share one mass: 9.6 m × 7.2 m, 4 storeys of 2.8 m. A
building's *style* is its façade (balconies or loggias, 1.2 / 1.4 / 1.6 m deep) together with its roof (none,
a parapet, or a canopy):

![Roof types](docs/images/roofs.png)

**2. Edits only inside the edit zones.** Only three boxes may change: façade zone A, façade zone B, and the
roof zone. Everywhere else, the output is replaced with the input mass.

![Edit zones](docs/images/zones.png)

**3. Parts carry the styles.** DECOLLAGE gives each *part* of a shape its own style. Every façade shape
is labelled with three parts: 1 = zone A, 2 = zone B, 3 = the rest (walls and roof). At test time,
`--assign` names a style for each part, e.g. `A=balcony style, B=loggia style`. The rest takes zone A's
style.

![Part labels](docs/images/parts.png)

**4. Judged by sun.** Every result is measured: hours of direct sun on the windows (March, June,
December), outdoor balcony area and its sun, and how far the output strayed outside the zones. Each
result is compared with the flat building ("Before") and the rule-drawn design ("Designed target").

| Training data | Network | Result | Measured |
|---|---|---|---|
| 30 styles (flat, balcony, loggia of 10 buildings) with part labels | DECOLLAGE, 16³ → 256³ (0.8 m → 0.05 m cells) | a held-out building with a chosen style per zone, mass unchanged | sun on windows and outdoor space, area, mass changes |

---

## Quick start

Everything runs from this folder through a single script, `facade/run.sh`. Each step prints the original
DECOLLAGE command it runs, saves a log, and opens a summary page in the browser.

```bash
bash facade/run.sh setup              # once: .venv with the packages, builds the original cutils helper
bash facade/run.sh data               # make the 70 façade cases and export them in DECOLLAGE's data format
bash facade/run.sh show B006_mixAB    # look at one case in 3D
bash facade/run.sh check              # 1-epoch trial run (needs ≥ 48 GB of memory, see below)
bash facade/run.sh train              # the original training (20 epochs, 16 → 256)
bash facade/run.sh test               # the original --test, with balconies in A / loggias in B and the swap
bash facade/run.sh evaluate           # measure every output, 3D viewers, performance page, checks
```

> **Memory:** training at the original 16 → 256 setting needs about **48 GB or more** of GPU or unified
> memory. On a 16 GB Mac it was measured at over 36 GB and the machine swapped to disk, so `check` and
> `train` stop with a message on smaller machines (`FORCE=1` runs them anyway). `data`, `show`, `test` with
> a trained checkpoint, and `evaluate` all run on a 16 GB Mac.

Step-by-step details, file formats and measurements are in **[`facade/FACADE.md`](facade/FACADE.md)**.

---

## Folder structure: what each file does

```
decollage_compex2/
│
├── README.md                  this page
├── README_original.md         the original DECOLLAGE README (method, citation, original commands)
├── LICENSE                    original MIT licence
├── teaser.svg                 original teaser image
├── environment.yml            the original conda environment (CUDA)
│
│   ── the original DECOLLAGE code ───────────────────────────────────────────
├── main.py              (*)   command-line entry: --train, --test, ... ; adds --assign for façades
├── modelAEPM.py         (*)   the model: data loading with part labels, augmentation, training, test
├── modelAEP_GD.py             generator and discriminator networks
├── utils.py                   voxel helpers, marching cubes, mesh writing
├── binvox_rw.py, binvox_rw_faster.py   read / write .binvox voxel files
├── cutils.pyx, setup.py       small Cython helper (built by `run.sh setup`)
├── gui/                       the original interactive demo (gui_demo.py, demo_video.mp4), unchanged
├── splits/                    lists of style shapes; run.sh data adds the facade lists
├── data/  checkpoint/         filled by `data` and `train` (not in git)
│
│   ── everything added for façades ──────────────────────────────────────────
├── docs/images/               the pictures on this page (made by facade/toolkit/make_readme_images.py)
└── facade/
    ├── FACADE.md              the full guide: steps, memory, data format, changes, checks
    ├── run.sh                 the one script you run (setup / data / show / check / train / test / evaluate)
    ├── facade.py              the commands behind run.sh (generate, export, ingest, evaluate, preview, validate)
    ├── requirements.txt       pinned packages for .venv (torch 2.8.0, numpy 1.23.5, h5py, opencv, ...)
    ├── examples/              my_building.json: put in your own building geometry
    ├── notebooks/             every .py file as a Jupyter notebook, one cell per function, with notes (reading only)
    └── toolkit/
        ├── facade_data.py         exports cases to DECOLLAGE's layout: .binvox + segmentation_voxel.hdf5 + splits
        ├── make_notebooks.py      writes facade/notebooks/
        ├── make_readme_images.py  draws docs/images/
        ├── binvox_np.py           fast binvox reading / writing with numpy
        ├── browser_check.js       paste into a viewer page's console: checks the 3D view against its data
        └── compex2/               the façade toolkit (pure Python, no packages needed)
            ├── config.py          every fixed number: 0.1 m grid, the one mass, balcony depths, roof sizes, sun dates
            ├── generator.py       draws one building: mass, zones A/B, balconies, loggias, parapet or canopy
            ├── dataset.py         samples the 14 buildings and splits them train / dev / acceptance
            ├── caseformat.py      the case format: case.json + gzip grids (target, flat, edit_mask, zones, semantic)
            ├── grid.py            binary voxel grids (stdlib only)
            ├── transform.py       case frame ↔ model frame (axes, crop, the 0.8 m lift)
            ├── ingest.py          reads a model output back onto its case and composites it with the mass
            ├── metrics.py         measurements: area, depth, spill outside zones, sun on windows / outdoor space
            ├── solar.py           sun positions and voxel ray marching for direct sun
            ├── performance.py     writes results/performance.html (before vs designed vs model)
            ├── viewer.py          offline 3D viewer page per result + the results index
            ├── explorer.py        interactive 3D explorer of one case (used by `show`)
            ├── show.py            opens the explorer for a case, building or your own JSON
            ├── mesh.py            turns voxels into merged faces for the viewers
            ├── pipeline.py        rule-drawn ("procedural") candidates and the results index
            ├── preview.py         the summary page each step opens (facade/preview/<step>.html)
            ├── trace.py           shows how DECOLLAGE's coarse conditioning sees each edit zone
            └── validate.py        all automatic checks → facade/validation/report.md
```

`(*)` = an original file with marked changes (see below). Every other original file is byte-identical
to the original code, and `evaluate` checks this.

Folders created by the steps (not in git): `.venv/`, `data/facade/`, `data/facade_test/`, `checkpoint/`,
`samples/`, and inside `facade/`: `cases/`, `results/`, `preview/`, `traces/`, `logs/`, `validation/`.

---

## What you get to look at

**3D viewer for every result** (`facade/results/index.html`): the flat input, the target, the raw network
output and the composited output side by side. Drag to rotate, with buttons for front, oblique and section
views. Added cells are shown in teal and removed cells in coral.

![3D result viewer](docs/images/viewer.jpg)

**Performance page** (`facade/results/performance.html`): one table per building. Changes against
"Before" are green when better and red when worse. A sentence in plain words sums up each row.

![Performance page](docs/images/performance.jpg)

**Step pages** (`facade/preview/<step>.html`): each step opens a short page saying what was made and what
to check.

**Two kinds of test input.** `test` runs the held-out buildings B006 and B011 from two starting points:
- `from_flat`: the network must create balconies and loggias from the bare mass.
- `from_mixAB` / `from_mixBA`: the coarse blocks are already there (the usual DECOLLAGE use), and the
  styles add the detail.

---

## Changes to the original DECOLLAGE code

Only `main.py` and `modelAEPM.py` are changed. Each change is marked `# FACADE:` in the code.

| Where | What | Why |
|---|---|---|
| `main.py` | `PYTORCH_ENABLE_MPS_FALLBACK=1` | lets the Apple-silicon GPU fall back to the CPU for 3D ops it lacks |
| `main.py` | new `--assign` option | the original `--test` uses fixed chair/table style ids; façades choose styles for parts by name |
| `modelAEPM.py` `SETTINGS` | adds `"facade"`: 3 parts, no combination, no rotation | the original stops on an unknown category |
| `modelAEPM.py` device | uses `mps` when there is no CUDA, unless `FACADE_DEVICE=cpu` | the original knows only CUDA or CPU |
| `modelAEPM.py` augmentation | `FACADE_NUM_AUGMENTATION` (default 2560, as in the original) | allows a quick `check` and a lighter run |
| `modelAEPM.py` `test()` | skips hidden files, sorts the test folder; with `--assign` also saves voxels (`.npz`) | `.DS_Store` on macOS; meshes alone cannot be measured on the case grid |

The full table, with measurements, is in [`facade/FACADE.md`](facade/FACADE.md#changes-to-the-original-code).

---

## Requirements and limits

- **Training needs a large machine:** at least 48 GB of GPU or unified memory, ideally CUDA, as in the
  original `environment.yml`. Before the first epoch, preprocessing builds 2,560 augmented copies of the 30
  styles, which takes about 4 hours and 10 GB. `FACADE_NUM_AUGMENTATION=512` shortens this.
- **The sun numbers measure solar access, not comfort.** They come from sun rays on a voxel model at
  latitude 40°, with no rooms, glass or weather and no surrounding buildings. Interior daylight and thermal
  comfort need a dedicated tool (for example Radiance or EnergyPlus) run on these geometries.
- **The data is synthetic:** 14 rule-drawn buildings of one mass. Real buildings go in through
  `facade/examples/my_building.json`.

## Credits

DECOLLAGE: Qimin Chen, Zhiqin Chen, Vladimir G. Kim, Noam Aigerman, Hao Zhang, Siddhartha Chaudhuri.
*DECOLLAGE: 3D Detailization by Controllable, Localized, and Learned Geometry Enhancement*, ECCV 2024. See
[`README_original.md`](README_original.md) for the citation.
