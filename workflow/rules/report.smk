rule multiqc:
    input:
        expand(OUTDIR + "/qc/{sample}.fastp.json", sample=SAMPLES),
        expand(OUTDIR + "/quast/{sample}/report.tsv", sample=SAMPLES),
    output:
        html=OUTDIR + "/multiqc/multiqc_report.html",
    log:
        "logs/multiqc.log",
    conda:
        "../envs/multiqc.yaml"
    params:
        indir=OUTDIR,
        outdir=OUTDIR + "/multiqc",
    shell:
        "multiqc {params.indir} -o {params.outdir} --force > {log} 2>&1"
