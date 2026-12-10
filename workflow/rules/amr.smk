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
        fa=OUTDIR + "/genomes/{sample}.fna",
        db=config["dbs"]["amrfinder"],
    output:
        tsv=OUTDIR + "/amr/{sample}.amrfinder.tsv",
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
        tsvs=expand(OUTDIR + "/amr/{sample}.amrfinder.tsv", sample=SAMPLES),
    output:
        tsv=OUTDIR + "/amr/amrfinder_all.tsv",
    shell:
        "head -1 {input.tsvs[0]} > {output.tsv}; "
        "for f in {input.tsvs}; do tail -n +2 $f >> {output.tsv}; done"
