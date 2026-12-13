rule shovill:
    input:
        r1=f"{OUTDIR}/qc/{{sample}}_1.fastq.gz",
        r2=f"{OUTDIR}/qc/{{sample}}_2.fastq.gz",
    output:
        fa=f"{OUTDIR}/assembly/{{sample}}/contigs.fa",
    log:
        "logs/shovill/{sample}.log",
    conda:
        "../envs/shovill.yaml"
    threads: 4
    resources:
        mem_gb=config["mem_gb"],
    params:
        outdir=lambda w, output: os.path.dirname(output.fa),
        gsize=config.get("gsize", "5.5M"),
        depth=60,
        minlen=200,
    shell:
        "shovill --R1 {input.r1} --R2 {input.r2} "
        "--outdir {params.outdir} --force "
        "--assembler skesa "
        "--gsize {params.gsize} --depth {params.depth} "
        "--minlen {params.minlen} "
        "--cpus {threads} --ram {resources.mem_gb} > {log} 2>&1"


rule quast:
    input:
        fa=f"{OUTDIR}/assembly/{{sample}}/contigs.fa",
    output:
        report=f"{OUTDIR}/quast/{{sample}}/report.tsv",
    log:
        "logs/quast/{sample}.log",
    conda:
        "../envs/quast.yaml"
    threads: 2
    params:
        outdir=lambda w, output: os.path.dirname(output.report),
    shell:
        "quast.py {input.fa} -o {params.outdir} "
        "--threads {threads} --labels {wildcards.sample} > {log} 2>&1"


rule rename_assembly:
    input:
        f"{OUTDIR}/assembly/{{sample}}/contigs.fa",
    output:
        f"{OUTDIR}/genomes/{{sample}}.fna",
    log:
        "logs/rename_assembly/{sample}.log",
    conda:
        "../envs/base.yaml"
    shell:
        "cp {input} {output} 2> {log}"
