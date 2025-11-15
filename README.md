## DNA-seq Workflow

This repository contains the overall steps and script for processing DNA-seq data for target sequence analysis.
The file *dnaseq.sh* is a bash script laying out the commands to process fastq files and perform variant calling.

Workflow steps:

1. Download reference human genome reference (e.g. hg38).
2. Create reference index and dictionary files with samtools.
3. Create bwa indices for the reference genome file with bwa.
4. Aligned reads with bwa mem.
5. Filter mapped reads and convert alignment file from sam to bam format.
6. Create tag for aligned read mates with samtools.
7. Sort aligned reads by coordinate with samtools.
8. Index aligned reads with samtools.
9. Detect single nucleotide variants (SNVs) and indels from aligned reads with gatk Mutect2.
10. Filter detected SNVs and indels with gatk Mutect2.
11. Visualize and inspect aligned reads and variants with IGV.

To run the script invoke the command line:

```
sh dnaseq.sh
```

Using as an example data from NCBI BioProject *PRJNA714799*, the script was used to process sample *SRR13974039*.
The file *SRR13974039_filtered.vcf* contains the (filtered) variants from sample *SRR13974039*. The *KRAS_exon2_igv.png* file is an IGV screenshot of the read coverage associated with the KRAS gene. A zoom into exon 2 showed the presence of known oncogenic variants such as G12D, a known biomarker. The IGV coverage track shows a low coverage at exon 2 (1348 mapped reads). The lower read coverage limits the ability to perform variant calling with high degree of confidence and making reliable inferences. A more interactive way of visualizing the data would be to use the *igv-reports* python package, which allows simultaneous visualization of variants and read coverage in a single interactive html file.
