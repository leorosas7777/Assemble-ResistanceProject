rule mlst:
    input:
        fa=OUTDIR + "/genomes/{sample}.fna",
    output:
        tsv=OUTDIR + "/mlst/{sample}.tsv",
    log:
        "logs/mlst/{sample}.log",
    conda:
        "../envs/mlst.yaml"
    shell:
        "mlst {input.fa} > {output.tsv} 2> {log}"


rule mlst_summary:
    input:
        tsvs=expand(OUTDIR + "/mlst/{sample}.tsv", sample=SAMPLES),
    output:
        tsv=OUTDIR + "/mlst/mlst_all.tsv",
    shell:
        "cat {input.tsvs} > {output.tsv}"


rule kleborate:
    input:
        fas=expand(OUTDIR + "/genomes/{sample}.fna", sample=SAMPLES),
    output:
        outdir=directory(OUTDIR + "/kleborate"),
    log:
        "logs/kleborate.log",
    conda:
        "../envs/kleborate.yaml"
    threads: 4
    shell:
        "kleborate -a {input.fas} -o {output.outdir} "
        "-p kpsc --trim_headers > {log} 2>&1"
