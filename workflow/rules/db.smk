rule db_load:
    input:
        samples=config["samples"],
        amr=f"{OUTDIR}/amr/amrfinder_all.tsv",
        kleborate=f"{OUTDIR}/kleborate",
        genomes=expand(f"{OUTDIR}/genomes/{{sample}}.fna", sample=SAMPLES),
    output:
        touch=f"{OUTDIR}/db/load.txt",
    log:
        "logs/db_load.log",
    conda:
        "../envs/db.yaml"
    params:
        genomes_dir=lambda w, input: os.path.dirname(input.genomes[0]),
        db_dir=config["dbs"]["amrfinder"],
        smk_version=SMK_VERSION,
        klebfile=f"{OUTDIR}/kleborate/klebsiella_pneumo_complex_output.txt",
    shell:
        "python workflow/scripts/load_to_db.py "
        "--samples {input.samples} --amr {input.amr} "
        "--kleborate {params.klebfile} --genomes {params.genomes_dir} "
        "--db-dir {params.db_dir} --snakemake-version {params.smk_version} "
        "--touch {output.touch} > {log} 2>&1"
