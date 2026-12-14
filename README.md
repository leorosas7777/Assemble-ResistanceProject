# Genomic Surveillance of Antimicrobial Resistance in *Klebsiella*

[![CI](https://github.com/leorosas7777/Assemble-ResistanceProject/actions/workflows/ci.yml/badge.svg)](https://github.com/leorosas7777/Assemble-ResistanceProject/actions/workflows/ci.yml)

A reproducible Snakemake pipeline that goes from raw sequencing reads to a
queryable epidemiological report: assembly, typing, detection of resistance and
virulence genes, mobile-element localization, and loading into PostgreSQL for
surveillance queries.

Case study: 66 carbapenem-resistant *Klebsiella* isolates collected between 2015
and 2019 at a tertiary-care hospital in Lima, Peru
([BioProject PRJNA990326](https://www.ncbi.nlm.nih.gov/bioproject/PRJNA990326)).

## Questions it answers

- Which clones circulate, and how does that change over time?
- Which resistance genes does each isolate carry, and against which drugs?
- Does resistance spread by clonal expansion or by horizontal transfer?
- Which isolates combine high virulence with carbapenem resistance?
- Which isolates have a documented phage or depolymerase candidate?

## Key findings

**Carbapenemase replacement in 2017.** KPC-2 dominates 2015-2016 (10/10
isolates); NDM-1 dominates from 2017 onward (46/56). IMP-74 appears only during
2017, in five isolates across four unrelated clones.

**The dissemination mechanism also changed.** During the KPC era, 9 of 10
isolates belong to a single lineage (ST5688). During the NDM era, `blaNDM-1` is
found across 14 distinct sequence types. The 2017 peak (36 isolates) is
polyclonal rather than a single-clone outbreak, which points to a mobile element
rather than clonal transmission.

**Clinical significance of that shift.** KPC-2 is a serine carbapenemase and
remains susceptible to modern inhibitor combinations; NDM-1 and IMP-74 are
metallo-beta-lactamases and are not. The transition therefore represents a
narrowing of treatment options, not merely a change of genotype.

**Three taxa in the collection.** *K. pneumoniae*, *K. quasipneumoniae* subsp.
*quasipneumoniae* (ST5688, the KPC-2 carrier) and *K. quasipneumoniae* subsp.
*similipneumoniae* (ST1224). These were detected because the MLST scheme was
left on auto-detection instead of being forced to *K. pneumoniae*.

**Dual carbapenemase.** ST11 and ST37 carry KPC-2 and NDM-1 simultaneously.

**Porin truncations.** The major clones accumulate porin-disrupting mutations
alongside the carbapenemase (`ompK36_S139WfsTer2` in ST45, `ompK35_W45Ter` in
ST5688), a combination that further raises resistance levels.

**Resistance-virulence convergence.** SRR26291064 (ST147, KL64) combines a
virulence score of 3, a carbapenemase, and 25 resistance genes.

## Mobile elements and phage therapy candidates

**Where resistance lives.** Across the six genomes analysed with geNomad,
`blaKPC-2` was located on plasmid contigs in all three isolates carrying it, as
was `blaIMP-74`. A single 118 kb conjugative plasmid carries eight resistance
genes simultaneously (`sul1`, `sul2`, `qnrVC1`, `dfrA46`, `aac(6')-Ib-cr5`,
`blaOXA-1`, `catB3`, `arr-3`). `blaNDM-1` remains unresolved: it falls on a
5,032 bp contig, too short for confident classification. That is evidence of
assembly fragmentation, not of chromosomal location — NDM-1 genetic
environments are flanked by repeated insertion sequences that short reads cannot
span. Resolving it would require long-read sequencing.

**Phage candidates.** Capsule type determines which phage can adsorb. Cross-
referencing the collection's capsule types against a manually curated table of
phages and depolymerases reported in the literature
(`data/reference/phage_depolymerases.tsv`):

| Status | Isolates | Capsule types |
|---|---|---|
| Reported candidate available | 33 | KL9, KL21, KL54, KL60, KL62, KL64, KL114 |
| No reported candidate | 27 | KL14, KL15, KL24, KL116, KL118, KL127, KL136, KL141, KL163 |
| Capsule null | 5 | — |

Coverage falls on the clones that matter most: the dominant lineage (ST45,
KL62, 19 isolates) and the ST147 isolates (KL64), including the
convergence isolate above, all have described agents. The gaps concentrate in
KL127 (11 isolates of the ST5688 *K. quasipneumoniae* lineage) and KL15 (6
isolates of ST11), both multidrug-resistant and without a described
depolymerase.

The five capsule-null isolates are reported separately because they lack the
receptor entirely; capsule-dependent strategies do not apply to them.

> **Caveat.** Listed candidates come from published literature on the capsule
> type, not from predictions about these specific isolates. Actual
> susceptibility additionally depends on post-adsorption defences (CRISPR,
> restriction-modification systems) and requires experimental confirmation by
> phagogram.

## Architecture

![Pipeline rules](docs/rulegraph.svg)

| Stage | Tool |
|---|---|
| Read QC and trimming | fastp |
| Assembly | Shovill (SKESA) |
| Assembly metrics | QUAST |
| Resistance and virulence | AMRFinderPlus (`--organism Klebsiella_pneumoniae --plus`) |
| MLST typing | mlst (auto-detected scheme) |
| Species, capsule, virulence | Kleborate v3 (`--preset kpsc`) |
| Plasmids and prophages | geNomad |
| Aggregate report | MultiQC |
| Storage and queries | PostgreSQL 16 |

## Running it

Requirements: Docker, Miniforge, and roughly 40 GB of free disk space.

```bash
git clone https://github.com/leorosas7777/Assemble-ResistanceProject.git
cd Assemble-ResistanceProject

mamba env create -f environment.yml
mamba activate p2-amr

cp .env.example .env          # set your own password
docker compose up -d          # PostgreSQL with the schema applied

./scripts/download_all.sh     # fetch FASTQ files from ENA
snakemake --cores 4 --sdm conda -s workflow/Snakefile
```

Surveillance queries live in `sql/queries/`:

```bash
for q in sql/queries/*.sql; do
  docker compose exec -T db psql -U amr -d amr_surveillance < "$q"
done
```

## Design decisions

**Snakemake rather than Nextflow.** The reference implementation in this space
([Bactopia](https://doi.org/10.1128/mSystems.00190-20)) is written in Nextflow;
this project reimplements the approach in Snakemake with purpose-written rules
rather than assembling existing modules.

**SKESA rather than SPAdes.** SPAdes exhausted the available memory (6 GB)
during extension-index construction. SKESA is designed for bacterial isolates,
uses less memory and is several times faster. It is the assembler used in NCBI's
Pathogen Detection pipeline.

**Auto-detected MLST scheme.** Forcing `kpneumoniae` would have concealed the
15 isolates that are not *K. pneumoniae*.

**Traceability in the database.** Every finding records the AMRFinderPlus
database version and a run identifier, so results are reproducible and
comparable across executions.

**A single table for resistance, stress and virulence.** AMRFinderPlus emits all
three in the same format; splitting them into separate tables would have
duplicated structure for no benefit. A view exposes virulence separately.

**Reporting "indeterminate" rather than "chromosomal".** Genes on contigs
shorter than 20 kb that geNomad cannot classify are reported as indeterminate.
Absence of signal is not evidence of absence.

## Validation

The carbapenemase genes detected (KPC-2, NDM-1, IMP-74) match those reported in
the original publication for this BioProject, as does the shift in dominant
carbapenemase from 2017 onward.

## Limitations

- Public metadata provides only the collection year, so temporal analysis is at
  annual resolution.
- One isolate was not typed by Kleborate, falling outside the *K. pneumoniae*
  species complex.
- Polyclonality observations rest on MLST; confirming them would require
  SNP-based phylogenetic analysis.
- geNomad was run on a 6-genome subset rather than the full collection, for
  compute reasons. The plasmid localization findings are therefore descriptive
  rather than quantitative.
- The phage candidate table is a manually curated literature snapshot, not an
  exhaustive or automatically updated database.

## Stack

Snakemake 9 · conda/mamba · Docker · PostgreSQL 16 · GitHub Actions · Python
