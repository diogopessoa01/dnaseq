#!/bin/bash

ref="hg38.fa"
FASTQ_FILES=$(ls *_1.fastq | cut -d "_" -f 1 | sort -u)

# Index reference genome
samtools faidx ${ref}

# Create reference dictionary (for gatk).
samtools dict -o ${ref}.dict ${ref}

# Create bwa reference indices.
bwa index ${ref}

# Loop through available samples.
for id in ${FASTQ_FILES};
do
    echo ${id}
    r_1="${id}_1.id"
    r_2="${id}_2.id"
    
    # Align reads with bwa.
    bwa mem -R "@RG\tID:${fastq}\tSM:${fastq}\tPL:ILLUMINA" -o ${id}.sam ${ref} ${r_1} ${r_2}
    
    # Select mapped reads and convert from sam to bam format.
    samtools view -F 4 -b -o ${id}.bam ${id}.sam
    
    # Tag read mate pairs.
    samtools fixmate ${id}.bam ${id}_fixmate.bam
    
    # Sort reads by coordinate.
    samtools sort -o ${id}_sorted.bam ${id}_fixmate.bam
    
    # Index mapped reads.
    samtools index ${id}_sorted.bam
    
    # Call somatic variants.
    gatk Mutect2 -R ${ref} -I ${id}_sorted.bam -O ${id}_unfiltered.vcf
    
    # Filter detected variants.
    gatk FilterMutectCalls -R ${ref} -V ${id}_unfiltered.vcf -O ${id}_filtered.vcf
    
    # Visualize aligned reads with IGV.
    #sh igv.sh

    # Visualize aligned reads and variants with igv-reports.
    #create_report ${id}_filtered.vcf \
    #--fasta ${ref}.fa \
    #--flanking 1000 \
    #--samples ${id} \
    #--sample-columns DP GQ \
    #--tracks ${id}_filtered.vcf ${id}_sorted.bam \
    #--title "${id} IGV Variant Inspector" \
    #--output ${id}_vcf.html
done
