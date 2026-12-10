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
        gsize="5.5M",
        depth=60,
        minlen=200,
    shell:
        "shovill --R1 {input.r1} --R2 {input.r2} "
        "--outdir {params.outdir} --force "
        "--assembler skesa "
        "--gsize {params.gsize} --depth {params.depth} "
        "--minlen {params.minlen} "
        "--cpus {threads} --ram {resources.mem_gb} > {log} 2>&1"
