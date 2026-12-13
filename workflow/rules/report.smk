rule multiqc:
    input:
        expand(f"{OUTDIR}/qc/{{sample}}.fastp.json", sample=SAMPLES),
        expand(f"{OUTDIR}/quast/{{sample}}/report.tsv", sample=SAMPLES),
    output:
        html=f"{OUTDIR}/multiqc/multiqc_report.html",
    log:
        "logs/multiqc.log",
    conda:
        "../envs/multiqc.yaml"
    params:
        indir=lambda w: OUTDIR,
        outdir=lambda w, output: os.path.dirname(output.html),
    shell:
        "multiqc {params.indir} -o {params.outdir} --force > {log} 2>&1"
