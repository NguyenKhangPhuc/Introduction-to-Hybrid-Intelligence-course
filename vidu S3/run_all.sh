#!/bin/bash
#SBATCH --account=project_2021654
#SBATCH --partition=gpumedium
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=72
#SBATCH --gres=gpu:gh200:4
#SBATCH --time=04:00:00
#SBATCH --output=/scratch/project_2021654/knguyen/vidu-outputs/all-%j.out

module load python-pytorch/2.13 ffmpeg
module load gcc/15.2.0 cuda/13.0.2
source /projappl/project_2021654/knguyen/vidu-venv/bin/activate
export HF_HOME=/scratch/project_2021654/knguyen/hf-cache
export HF_HUB_OFFLINE=1

VARIANT=pro
D=/users/knguyen/data
O=/scratch/project_2021654/knguyen/vidu-outputs
cd /scratch/project_2021654/knguyen/Vidu-S3

run() {
  name=$1; img=$2; aud=$3; tl=$4
  # duration = audio length rounded down to a multiple of 0.5 s,
  # and 0.5 s less if the audio is an exact multiple (it must fully cover the duration)
  alen=$(ffprobe -v error -show_entries format=duration -of default=nw=1:nk=1 $D/$aud)
  dur=$(awk -v a="$alen" 'BEGIN{d=int(a*2)/2; if (d>=a-0.01) d-=0.5; print d}')
  out=$O/$VARIANT-$name-${dur}s.mp4
  if [ -e "$out" ]; then echo "=== SKIP $name (output exists) ==="; return; fi
  echo "=== START $name audio=${alen}s duration=${dur}s $(date) ==="
  bash scripts/run_avatar.sh --variant $VARIANT \
    --image $D/$img --audio $D/$aud \
    --prompt-file $D/vidu-timelines/$tl \
    --duration $dur --output $out || echo "=== FAILED $name ==="
  echo "=== END $name $(date) ==="
}

run correct-audio-and-photo  phuc-nguyen.jpg  audio-for-experiment.wav   correct-audio-and-photo.json
run wall_example             wall-image.jpg    audio-for-experiment.wav   wall_example.json
run experiment_vietnamese    phuc-nguyen.jpg   vietnamese-language.wav    experiment_vietnamese.json
run experiment_silent        phuc-nguyen.jpg   silent.wav                 experiment_silent.json
run silent_smile             phuc-nguyen.jpg   silent.wav                 silent_smile.json
run experiment_anime         anime.jpg         audio-for-experiment.wav   experiment_anime.json