#!/bin/bash
#SBATCH --job-name=STAR_align
#SBATCH --output=/scratch/drfz/Melanie.Nuesch/logs/star_%A_%a.out
#SBATCH --error=/scratch/drfz/Melanie.Nuesch/logs/star_%A_%a.err
#SBATCH --cpus-per-task=12
#SBATCH --mem=40G
#SBATCH --array=1-100%20  # Runs lines 1-100, max 20 at a time

# ______________________________________
# STAR Alignment SLURM array script
# Optimized for the Enclave. Melanie Nuesch. May 2026
# ______________________________________

# 1. Ensure your local bin is in the PATH (since you installed STAR locally)
export PATH="$HOME/.local/bin:$PATH"

# 2. Define HPC-optimized paths (Use /scratch!)
REF="/scratch/drfz/Melanie.Nuesch/Ref/star_index_2.7.11b"
SAMPLEFILE="/scratch/drfz/Melanie.Nuesch/KI_RA_filenames.txt"
SAMPLEDIR="/scratch/drfz/Melanie.Nuesch"
OUTDIR="/scratch/drfz/Melanie.Nuesch/Map"
EXT="fastq.gz"
THR=$SLURM_CPUS_PER_TASK

# Ensure output directory exists
mkdir -p "${OUTDIR}"

# 3. Extract the specific sample ID for this array task
# SLURM_ARRAY_TASK_ID corresponds to the line number in your sample file
SMP=$(sed -n "${SLURM_ARRAY_TASK_ID}p" "${SAMPLEFILE}" | awk '{print $1}')

# Exit if the sample name is empty (e.g., end of file)
if [ -z "$SMP" ]; then
    echo "No sample ID found for array task $SLURM_ARRAY_TASK_ID"
    exit 0
fi

start=$(date +%s)
echo "Executing on node: $HOSTNAME"
echo "Processing sample: ${SMP}"

# 4. The STAR Command
# Note: 'zcat' is generally preferred over 'gunzip -c' on Linux clusters for speed
STAR --runThreadN ${THR} \
    --genomeDir ${REF} \
    --readFilesIn ${SAMPLEDIR}/${SMP}_R1_001.${EXT} ${SAMPLEDIR}/${SMP}_R2_001.${EXT} \
    --readFilesCommand zcat \
    --outFileNamePrefix ${OUTDIR}/${SMP}_ \
    --outSAMtype BAM SortedByCoordinate \
    --bamRemoveDuplicatesType UniqueIdentical \
    --quantMode GeneCounts

end=$(date +%s)
runtime=$((end-start))
echo "Sample ${SMP} completed in ${runtime} seconds."