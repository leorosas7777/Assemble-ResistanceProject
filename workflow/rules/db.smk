rule db_load:
    input:
        samples=config["samples"],
        amr=OUTDIR + "/amr/amrfinder_all.tsv",
        kleborate=OUTDIR + "/kleborate",
        genomes=expand(OUTDIR + "/genomes/{sample}.fna", sample=SAMPLES),
    output:
        touch=OUTDIR + "/db/load.txt",
    log:
        "logs/db_load.log",
    params:
        genomes_dir=OUTDIR + "/genomes",
        db_dir=config["dbs"]["amrfinder"],
        klebfile=OUTDIR + "/kleborate/klebsiella_pneumo_complex_output.txt",
    shell:
        "python workflow/scripts/load_to_db.py "
        "--samples {input.samples} --amr {input.amr} "
        "--kleborate {params.klebfile} --genomes {params.genomes_dir} "
        "--db-dir {params.db_dir} --touch {output.touch} > {log} 2>&1"
