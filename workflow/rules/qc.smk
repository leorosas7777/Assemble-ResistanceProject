rule fastp:
    input:
        r1="data/raw/{sample}_1.fastq.gz",
        r2="data/raw/{sample}_2.fastq.gz",
    output:
        r1=f"{OUTDIR}/qc/{{sample}}_1.fastq.gz",
        r2=f"{OUTDIR}/qc/{{sample}}_2.fastq.gz",
        html=f"{OUTDIR}/qc/{{sample}}.fastp.html",
        json=f"{OUTDIR}/qc/{{sample}}.fastp.json",
    log:
        "logs/fastp/{sample}.log",
    conda:
        "../envs/fastp.yaml"
    threads: 4
    shell:
        "fastp -i {input.r1} -I {input.r2} "
        "-o {output.r1} -O {output.r2} "
        "--detect_adapter_for_pe "
        "--cut_front --cut_tail --cut_mean_quality 20 "
        "--length_required 50 --thread {threads} "
        "--html {output.html} --json {output.json} 2> {log}"
