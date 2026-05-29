#!/bin/bash
#SBATCH --job-name=STAR_index_ki_mel
#SBATCH --partition=big
#SBATCH --time=04:00:00
#SBATCH --cpus-per-task=32
#SBATCH --mem=100G
#SBATCH --output=/scratch/drfz/Melanie.Nuesch/logs/star_index_%j.out
#SBATCH --error=/scratch/drfz/Melanie.Nuesch/logs/star_index_%j.err
#SBATCH --mail-type=ALL
#SBATCH --mail-user=Melanie.Nuesch@drfz.de

# ______________________________________
# STAR index generation script. (Done once per version)
# Adapted for drfz cluster. Melanie Nuesch. May 2026.
# ______________________________________

# STAR index generation script. Author: Melanie Nuesch. July 2023
# genome index for star was made using the following files and version:
# wget https://ftp.ebi.ac.uk/pub/databases/gencode/Gencode_human/release_41/gencode.v41.primary_assembly.annotation.gtf.gz
# wget https://ftp.ebi.ac.uk/pub/databases/gencode/Gencode_human/release_41/GRCh38.primary_assembly.genome.fa.gz

# Ensure your local bin is in the PATH (replacing the old module load command)
export PATH="$HOME/.local/bin:$PATH"

# Define parameters using the high-performance scratch space
FASTA="/scratch/drfz/Melanie.Nuesch/Ref/Old_Ref/GRCh38.primary_assembly.genome.fa"
GTF="/scratch/drfz/Melanie.Nuesch/Ref/Old_Ref/gencode.v41.primary_assembly.annotation.gtf" 
outDir="/scratch/drfz/Melanie.Nuesch/Ref/star_index_2.7.11b"

start=$(date +%s)
echo "Running on host: $HOSTNAME"

# Create output directory
mkdir -p ${outDir}
cd ${outDir}

# The STAR Command
call="STAR \
    --runThreadN ${SLURM_CPUS_PER_TASK} \
    --runMode genomeGenerate \
    --genomeDir ${outDir} \
    --genomeFastaFiles ${FASTA} \
    --sjdbGTFfile ${GTF} \
    --sjdbOverhang 100"

echo "Executing: $call"
eval $call

end=$(date +%s)
runtime=$((end-start))
echo "Index generation completed in $runtime seconds."