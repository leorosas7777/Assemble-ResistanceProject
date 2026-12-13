rule shovill:
    input:
        r1=OUTDIR + "/qc/{sample}_1.fastq.gz",
        r2=OUTDIR + "/qc/{sample}_2.fastq.gz",
    output:
        fa=OUTDIR + "/assembly/{sample}/contigs.fa",
    log:
        "logs/shovill/{sample}.log",
    conda:
        "../envs/shovill.yaml"
    threads: 4
    resources:
        mem_gb=config["mem_gb"],
    params:
        outdir=OUTDIR + "/assembly/{sample}",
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
        fa=OUTDIR + "/assembly/{sample}/contigs.fa",
    output:
        report=OUTDIR + "/quast/{sample}/report.tsv",
    log:
        "logs/quast/{sample}.log",
    conda:
        "../envs/quast.yaml"
    threads: 2
    params:
        outdir=OUTDIR + "/quast/{sample}",
    shell:
        "quast.py {input.fa} -o {params.outdir} "
        "--threads {threads} --labels {wildcards.sample} > {log} 2>&1"


rule rename_assembly:
    input:
        OUTDIR + "/assembly/{sample}/contigs.fa",
    output:
        OUTDIR + "/genomes/{sample}.fna",
    shell:
        "cp {input} {output}"
