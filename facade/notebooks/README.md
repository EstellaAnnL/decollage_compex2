# Notebooks: reading copies of every .py file

Made by `python3 facade/toolkit/make_notebooks.py`. Open one in VS Code to read it cell by cell; the program itself runs from the .py files.

| Notebook | Cells | What the file does |
|---|---|---|
| [binvox_rw.py](binvox_rw.ipynb) | 13 | Reads and writes .binvox voxel files (third-party, by Daniel Maturana). |
| [binvox_rw_faster.py](binvox_rw_faster.ipynb) | 8 | Faster .binvox reader/writer used for evaluation output. |
| [main.py](main.ipynb) | 5 | Entry point of the original program. Reads the command-line options and calls one function of the model: train, test, prepvox, ui, ... |
| [modelAEPM.py](modelAEPM.ipynb) | 23 | The DECOLLAGE model wrapper `IM_AE`: loads style shapes with part labels, augments them, trains a coarse-to-fine generator with one discriminator per level, tests with a style per part. |
| [modelAEP_GD.py](modelAEP_GD.ipynb) | 32 | The neural networks of DECOLLAGE: a multi-level generator (16 -> 256 in four x2 steps) and the per-level discriminators. |
| [setup.py](setup.ipynb) | 2 | Builds the Cython helper `cutils` (run once by `run.sh setup`). |
| [utils.py](utils.ipynb) | 18 | Helpers: read .binvox voxel files, write .ply meshes and a small voxel ray-caster that draws the preview pictures. |
| [facade/facade.py](facade/facade.ipynb) | 14 | Command-line front of the facade tools: generate, data, show, preview, evaluate, validate. `run.sh` calls it. |
| [facade/toolkit/binvox_np.py](facade/toolkit/binvox_np.ipynb) | 9 | Fast numpy .binvox reader/writer used by the export (same file format as the original). |
| [facade/toolkit/facade_data.py](facade/toolkit/facade_data.ipynb) | 24 | Bridges facade cases and this repository: exports cases to the original data format and splits, and reads the model outputs back for evaluation. |
| [facade/toolkit/make_notebooks.py](facade/toolkit/make_notebooks.ipynb) | 15 | Writes these notebooks. |
| [facade/toolkit/make_readme_images.py](facade/toolkit/make_readme_images.ipynb) | 15 | Draws the README pictures in docs/images/ from the facade cases: the five variants, the roof types, the edit zones and (DECOLLAGE) the part labels. |
| [facade/toolkit/compex2/__init__.py](facade/toolkit/compex2/__init__.ipynb) | 0 |  |
| [facade/toolkit/compex2/caseformat.py](facade/toolkit/compex2/caseformat.ipynb) | 15 | Reads a facade case folder (manifest + voxel grids) into a `Case` object. |
| [facade/toolkit/compex2/config.py](facade/toolkit/compex2/config.ipynb) | 2 | All fixed numbers of the facade study: voxel size, storey heights, zone sizes, solar sampling (latitude, days, hours). |
| [facade/toolkit/compex2/dataset.py](facade/toolkit/compex2/dataset.ipynb) | 7 | Builds the 14 buildings x 5 variants and their train/dev/test split. |
| [facade/toolkit/compex2/explorer.py](facade/toolkit/compex2/explorer.ipynb) | 7 | Browser page listing all cases. |
| [facade/toolkit/compex2/generator.py](facade/toolkit/compex2/generator.ipynb) | 8 | The procedural facade generator: a building mass, then balconies or loggias in zones A and B. |
| [facade/toolkit/compex2/grid.py](facade/toolkit/compex2/grid.ipynb) | 52 | The bit-packed voxel grid `Vox` (pure Python) and its set operations. |
| [facade/toolkit/compex2/ingest.py](facade/toolkit/compex2/ingest.ipynb) | 7 | Takes a model output, checks it, keeps the raw grid, composites it onto the building (edit zones only) and measures it. |
| [facade/toolkit/compex2/mesh.py](facade/toolkit/compex2/mesh.ipynb) | 6 | Turns voxels into a triangle mesh (exposed faces only) for the viewers. |
| [facade/toolkit/compex2/metrics.py](facade/toolkit/compex2/metrics.ipynb) | 14 | Measurements of one grid: added/removed volume per zone, outdoor and interior floor area, sun on windows and outdoor spaces. |
| [facade/toolkit/compex2/performance.py](facade/toolkit/compex2/performance.ipynb) | 13 | Writes results/performance.html: sun and space, before vs designed target vs model. |
| [facade/toolkit/compex2/pipeline.py](facade/toolkit/compex2/pipeline.ipynb) | 8 | Runs ingestion for the procedural reference cases and rebuilds the results index. |
| [facade/toolkit/compex2/preview.py](facade/toolkit/compex2/preview.ipynb) | 25 | The step summary pages facade/preview/<step>.html. |
| [facade/toolkit/compex2/show.py](facade/toolkit/compex2/show.ipynb) | 26 | `run.sh show`: the interactive 3D window for one case or building. |
| [facade/toolkit/compex2/solar.py](facade/toolkit/compex2/solar.ipynb) | 8 | Sun positions and voxel ray marching: does a point see the sun at a given hour? |
| [facade/toolkit/compex2/trace.py](facade/toolkit/compex2/trace.ipynb) | 8 | Traces one case through export and back, to show the data mapping. |
| [facade/toolkit/compex2/transform.py](facade/toolkit/compex2/transform.ipynb) | 9 | Axis transform between the case grid (x along facade, y out, z up) and the model grid. |
| [facade/toolkit/compex2/validate.py](facade/toolkit/compex2/validate.ipynb) | 28 | All checks of facade/validation/report.md. |
| [facade/toolkit/compex2/viewer.py](facade/toolkit/compex2/viewer.ipynb) | 9 | Writes the self-contained 3D viewer pages (WebGL) and the results index. |
| [gui/binvox_rw.py](gui/binvox_rw.ipynb) | 13 |  |
| [gui/gui_demo.py](gui/gui_demo.ipynb) | 69 | DECOLLAGE's own editing GUI (Open3D): paint a coarse voxel shape with part labels and detail it. Needs open3d, not installed here. |
| [gui/modelAEP_GD.py](gui/modelAEP_GD.ipynb) | 26 |  |
| [gui/setup.py](gui/setup.ipynb) | 2 |  |
| [gui/utils.py](gui/utils.ipynb) | 9 |  |
