rule amrfinder_db:
    output:
        db=directory(config["dbs"]["amrfinder"]),
    log:
        "logs/amrfinder_db.log",
    conda:
        "../envs/amrfinder.yaml"
    shell:
        "amrfinder_update -d {output.db} > {log} 2>&1"


rule amrfinderplus:
    input:
        fa=f"{OUTDIR}/genomes/{{sample}}.fna",
        db=config["dbs"]["amrfinder"],
    output:
        tsv=f"{OUTDIR}/amr/{{sample}}.amrfinder.tsv",
    log:
        "logs/amrfinder/{sample}.log",
    conda:
        "../envs/amrfinder.yaml"
    threads: 2
    params:
        organism="Klebsiella_pneumoniae",
    shell:
        "amrfinder --nucleotide {input.fa} --organism {params.organism} "
        "--plus --database {input.db}/latest --name {wildcards.sample} "
        "--threads {threads} --output {output.tsv} 2> {log}"


rule amr_summary:
    input:
        tsvs=expand(f"{OUTDIR}/amr/{{sample}}.amrfinder.tsv", sample=SAMPLES),
    output:
        tsv=f"{OUTDIR}/amr/amrfinder_all.tsv",
    log:
        "logs/amr_summary.log",
    conda:
        "../envs/base.yaml"
    shell:
        "( head -1 {input.tsvs[0]} > {output.tsv}; "
        "for f in {input.tsvs}; do tail -n +2 $f >> {output.tsv}; done ) 2> {log}"
