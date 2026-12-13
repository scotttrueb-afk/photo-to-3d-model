# Photo to 3D model (free, on a normal computer)

Turn **one photo of one object** into a textured 3D model, with no graphics card and no paid credits. This repo is the glue around a free open-source model, [TripoSR](https://github.com/VAST-AI-Research/TripoSR):

- `run.sh`: downloads TripoSR at one pinned version, applies a small patch so it runs on a plain CPU, installs what it needs in a throwaway Python environment, and runs it on your photo.
- `patches/triposr-cpu-no-torchmcubes.patch`: swaps `torchmcubes` (needs a compiler and a GPU-style build) for scikit-image's marching cubes, and pins background removal to the `u2net` model.
- `scripts/convert_to_glb.py`: turns TripoSR's `mesh.obj` + texture into one `.glb` file.
- `viewer/index.html`: a small three.js viewer that spins the model.
- `examples/`: the teapot photo we used, the model it produced, and the real run log.

This is a build from [Cyber Dad](https://cyberdad.pages.dev/). A Grok Bot did the work. Build notes, timings and the video are here: **https://cyberdad.pages.dev/builds/photo-to-3d-model/**

## Try it

You need git, **Python 3.10, 3.11 or 3.12** (TripoSR's pinned libraries do not install on 3.13; set `PYTHON=python3.11` if your default is newer), and about 5 GB of free disk space (the model download is large). A Linux shell (the only system we tested).

```bash
git clone https://github.com/scotttrueb-afk/photo-to-3d-model
cd photo-to-3d-model
./run.sh examples/teapot-photo.jpg output
# run.sh keeps its Python environment in .work/venv; use it to make a single .glb file:
.work/venv/bin/python scripts/convert_to_glb.py output/0/mesh.obj model.glb
```

To look at a model in the viewer, serve the folder (browsers will not load the file from `file://`):

```bash
python3 -m http.server 8000
# open http://localhost:8000/viewer/                      (the example teapot)
# open http://localhost:8000/viewer/?model=../model.glb   (yours)
```

Pick a photo of **one object on a plain background**. Background removal runs first.

## What we measured (one run, one photo)

From `examples/run.log`, on an 8-core CPU with no GPU:

| Step | Time |
| --- | --- |
| Model pass | 16.3 s |
| Mesh extraction | 394 s |
| Texture bake | 47 s |
| Whole command | 7 min 55 s |

The mesh had 97,551 vertices and 123,464 triangles. Cost: $0.

We re-ran this repo's `run.sh` end to end on the same photo on Dec 12, 2026 (Linux, Python 3.11, CPU only) to check the scripts still work. It finished in about a minute and a half and produced a 98,171-vertex, 123,804-triangle model, so results are close but not byte-identical to the original run, and timings depend heavily on the computer.

## What AI helped with

A Grok Bot found the model, wrote the CPU patch, ran it, and built the viewer and the video. A person picked the photo and checked the result.

## Honest limitations

- **The back of the model is a guess.** The model only ever saw the front of the teapot. The far side is what the AI thinks is probably there.
- It is slow on a CPU (about 8 minutes) and the download is big.
- It works from one photo of one object. Busy backgrounds, glass and shiny things do worse.
- We ran it on **one** photo. We have not tested it on a range of objects, and we make no claims about quality beyond that teapot.
- Tested on Linux only. `run.sh` may need changes on macOS or Windows.
- A free hosted alternative (TRELLIS on Hugging Face) did not work for us because the free quota was zero, so it is not part of this repo.

## License

The code and patch in this repo are MIT ([LICENSE](LICENSE)). TripoSR is MIT too, and its license notice from the pinned revision is in [licenses/TripoSR-MIT.txt](licenses/TripoSR-MIT.txt). The example photo and model are CC BY 4.0, credit Auckland Museum: see [ATTRIBUTION.md](ATTRIBUTION.md).
