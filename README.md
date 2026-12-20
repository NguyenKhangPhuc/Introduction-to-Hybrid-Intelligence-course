# Introduction to Hybrid Intelligence: Comparing Three Audio-Driven Avatar Generation Models

This repository contains the commands, job script, input configuration files and timing logs used in a course project that compares three audio-driven avatar generation models on the CSC Roihu supercomputer:

1. Avatar Forcing
2. LongCat-Video-Avatar 1.5
3. Vidu S3-Avatar (Pro)

The project studies how the three models are trained and how they generate video. It then runs them with the same inputs under six settings, and evaluates the naturalness of the generated videos together with their run time and resource use.

The repository does not contain model weights, copies of the model repositories, or the personal input data (portrait photo and voice recordings).

## Repository Structure

```
.
├── Avatar Forcing/
│   ├── commands.txt              Session setup and inference commands for every setting
│   └── anime-time-log.log        Timing log of the measured run
├── LongCat 1.5/
│   ├── commands.txt              Weight download, session setup and inference commands
│   ├── json-prompt/              Input files (image path, audio path, text prompt) per setting
│   │   ├── correct-photo-and-audio.json
│   │   ├── experiment_vietnamese.json
│   │   ├── experiment_silent.json
│   │   ├── silent_smile.json
│   │   ├── experiment_anime.json
│   │   └── wall_example.json
│   └── anime-time-log.log        Timing log of the measured run
├── vidu S3/
│   ├── run_all.sh                Slurm batch script that runs all six settings
│   ├── command.txt               Commands to submit and monitor the job
│   └── log.log                   Job log with start and end time of every setting
└── README.md
```

## Models

| Model | Paper | Code |
|---|---|---|
| Avatar Forcing | https://arxiv.org/abs/2601.00664 | https://github.com/TaekyungKi/AvatarForcing |
| LongCat-Video-Avatar 1.5 | https://arxiv.org/abs/2605.26486 | https://github.com/meituan-longcat/LongCat-Video |
| Vidu S3-Avatar | https://arxiv.org/abs/2612.05429 | https://github.com/shengshu-ai/Vidu-S3 |

## Prerequisites

| Requirement | Value used in this project |
|---|---|
| Cluster | CSC Roihu, NVIDIA GH200 GPUs |
| Avatar Forcing, LongCat | 1 GH200 GPU, 8 CPU cores, interactive session |
| Vidu S3-Avatar Pro | 4 GH200 GPUs, 72 CPU cores, batch job on the `gpumedium` partition |
| Modules (Avatar Forcing, LongCat) | `python-pytorch/2.10` |
| Modules (Vidu) | `python-pytorch/2.13`, `ffmpeg`, `gcc/15.2.0`, `cuda/13.0.2` |
| Python environments | One virtual environment per model, created from each repository's instructions |
| Disk space | More than 80 GB for the LongCat weights; Vidu Pro weights are of similar size |

A CSC project with GPU billing units is required. Replace the project number (`project_2021654`) and the user folder (`knguyen`) in all commands with your own values.

## Experimental Settings

| Setting | Image | Audio and prompt |
|---|---|---|
| S1 | Own portrait photo | English speech (18.9 s) |
| S2 | Own portrait photo | Vietnamese speech (13.8 s) |
| S3 | Own portrait photo | Silence (10 s), talking prompt |
| S4 | Own portrait photo | Silence (10 s), smiling prompt |
| S5 | 2D anime character | English speech (18.9 s) |
| S6 | Wall without a person | English speech (18.9 s) |

Notes:

1. Avatar Forcing has no text input. S3 was not run, and S4 was run on the silent audio without a prompt.
2. Avatar Forcing stops on S6 with the error "no face detected".
3. Avatar Forcing received the first 15 s of the English speech.
4. The Vidu job script shortens each audio to the longest multiple of 0.5 s that the audio fully covers (18.5 s, 13.5 s and 9.5 s).

## Usage

### Avatar Forcing

Follow `Avatar Forcing/commands.txt`:

1. Start an interactive session with one GH200 GPU.
2. Load `python-pytorch/2.10` and activate the virtual environment.
3. Run the inference command of each setting. Every command uses `--nfe 10 --a_cfg_scale 2 --u_cfg_scale 1 --seed 25`, and uses the preprocessed user frames in `data/user/` together with `data/user.wav`.

### LongCat-Video-Avatar 1.5

Follow `LongCat 1.5/commands.txt`:

1. Download the weights on a login node.
2. Start an interactive session with one GH200 GPU and source `env.sh`.
3. Run the `torchrun` command of each setting. All runs use the distilled model (`--use_distill`, 8 steps) at 480p, with `--mix_steps=0 --ref_img_index=10 --mask_frame_range=0`. The number of segments depends on the audio length: 6 for 18.9 s, 4 for 13.8 s and 3 for 10 s.

### Vidu S3-Avatar Pro

Submit the batch job from the folder that contains `run_all.sh`:

```bash
sbatch run_all.sh
```

Monitor the job and read the run time:

```bash
squeue -u $USER
sacct -j <jobid> --format=JobID,Elapsed,State,AllocTRES%50
grep -E "=== (START|END)" <path-to-job-log>
```

The script runs the six settings one after another and skips any setting whose output video already exists.

## Results Summary

Run time of a single run, including model loading:

| Model | Setting | GPUs | Audio | Wall-clock time | Per second of audio | GPU time per second of audio |
|---|---|---|---|---|---|---|
| Avatar Forcing | S5 | 1 | 15.0 s | 47 s | 3.1 s | 3.1 s |
| LongCat-Video-Avatar 1.5 | S1 | 1 | 18.9 s | 727 s | 38.5 s | 38.5 s |
| Vidu S3-Avatar Pro | S1 | 4 | 18.5 s | 287 s | 15.5 s | 62.1 s |

Output formats:

| Model | Resolution (portrait input) | Frame rate | Seed |
|---|---|---|---|
| Avatar Forcing | 512 x 512 face crop | 25 fps | 25 |
| LongCat-Video-Avatar 1.5 | 544 x 736 | 25 fps | 42 (fixed in the script) |
| Vidu S3-Avatar Pro | 896 x 1184 | 24 fps | 42 (fixed in the script) |

In the author's evaluation, LongCat-Video-Avatar 1.5 produced the most natural videos, Vidu S3-Avatar preserved identity well but had weak lip synchronisation, and Avatar Forcing was the fastest but changed the face of the reference image the most. The full evaluation and its limitations are described in the report.

## Acknowledgements

Hanliang Xie, teaching assistant of the course, gave directions and advice for this project. The three models belong to their respective authors; see their repositories for licences.