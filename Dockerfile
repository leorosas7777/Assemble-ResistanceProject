FROM condaforge/miniforge3:latest

LABEL org.opencontainers.image.source="https://github.com/leorosas7777/Assemble-ResistanceProject"
LABEL org.opencontainers.image.description="Pipeline de vigilancia genomica de AMR en Klebsiella"

WORKDIR /pipeline

COPY environment.yml .
RUN mamba env create -f environment.yml && mamba clean -afy
ENV PATH=/opt/conda/envs/p2-amr/bin:$PATH

COPY workflow/ workflow/
COPY config/ config/
COPY sql/ sql/
COPY scripts/ scripts/

ENTRYPOINT ["snakemake", "-s", "workflow/Snakefile", "--sdm", "conda"]
CMD ["--cores", "4"]
