rule mlst:
    input:
        fa=f"{OUTDIR}/genomes/{{sample}}.fna",
    output:
        tsv=f"{OUTDIR}/mlst/{{sample}}.tsv",
    log:
        "logs/mlst/{sample}.log",
    conda:
        "../envs/mlst.yaml"
    shell:
        "mlst {input.fa} > {output.tsv} 2> {log}"


rule mlst_summary:
    input:
        tsvs=expand(f"{OUTDIR}/mlst/{{sample}}.tsv", sample=SAMPLES),
    output:
        tsv=f"{OUTDIR}/mlst/mlst_all.tsv",
    log:
        "logs/mlst_summary.log",
    conda:
        "../envs/base.yaml"
    shell:
        "cat {input.tsvs} > {output.tsv} 2> {log}"


rule kleborate:
    input:
        fas=expand(f"{OUTDIR}/genomes/{{sample}}.fna", sample=SAMPLES),
    output:
        outdir=directory(f"{OUTDIR}/kleborate"),
    log:
        "logs/kleborate.log",
    conda:
        "../envs/kleborate.yaml"
    threads: 4
    shell:
        "kleborate -a {input.fas} -o {output.outdir} "
        "-p kpsc --trim_headers > {log} 2>&1"
