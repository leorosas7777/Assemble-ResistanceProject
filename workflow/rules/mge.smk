rule genomad_db:
    output:
        db=directory("resources/genomad_db"),
    log:
        "logs/genomad_db.log",
    conda:
        "../envs/genomad.yaml"
    shell:
        "genomad download-database resources/ > {log} 2>&1"


rule genomad:
    input:
        fa=f"{OUTDIR}/genomes/{{sample}}.fna",
        db="resources/genomad_db",
    output:
        virus=f"{OUTDIR}/genomad/{{sample}}/{{sample}}_summary/{{sample}}_virus_summary.tsv",
        plasmid=f"{OUTDIR}/genomad/{{sample}}/{{sample}}_summary/{{sample}}_plasmid_summary.tsv",
    log:
        "logs/genomad/{sample}.log",
    conda:
        "../envs/genomad.yaml"
    threads: 4
    params:
        outdir=lambda w, output: os.path.dirname(os.path.dirname(output.virus)),
        splits=16,
    shell:
        "genomad end-to-end --cleanup --splits {params.splits} "
        "--threads {threads} {input.fa} {params.outdir} {input.db} > {log} 2>&1"
