# Vigilancia genómica de resistencia antimicrobiana en *Klebsiella*

Pipeline reproducible en Snakemake que va de lecturas crudas a un reporte
epidemiológico consultable: ensamblaje, tipificación, detección de genes de
resistencia y virulencia, y carga a PostgreSQL para consultas de vigilancia.

Caso de estudio: 66 aislados de *Klebsiella* resistente a carbapenémicos
recolectados entre 2015 y 2019 en un hospital de tercer nivel en Lima, Perú
([BioProject PRJNA990326](https://www.ncbi.nlm.nih.gov/bioproject/PRJNA990326)).

## Qué responde

- ¿Qué clones circulan y cómo cambian en el tiempo?
- ¿Qué genes de resistencia carga cada aislado y a qué antibióticos afectan?
- ¿La resistencia se disemina por expansión clonal o por transferencia horizontal?
- ¿Qué aislados combinan resistencia alta con virulencia alta?

## Resultados principales

**Reemplazo de carbapenemasa en 2017.** KPC-2 domina en 2015 y 2016
(10/10 aislados); NDM-1 domina de 2017 en adelante (46/56). IMP-74 aparece
solo en 2017, en cinco aislados.

**El mecanismo de diseminación también cambió.** En la era KPC, 9 de 10
aislados pertenecen a un solo linaje (ST5688). En la era NDM, blaNDM-1
aparece en 14 secuenciotipos distintos. El pico de 2017 (36 aislados) es
policlonal, no un brote de un clon único. Esto sugiere que NDM-1 se disemina
por un elemento móvil y no por transmisión clonal.

**Tres taxones en la colección.** *K. pneumoniae*, *K. quasipneumoniae* subsp.
*quasipneumoniae* (ST5688, portador de KPC-2) y *K. quasipneumoniae* subsp.
*similipneumoniae* (ST1224). Se detectaron porque el esquema de MLST se dejó
en autodetección en vez de forzarlo a *K. pneumoniae*.

**Doble carbapenemasa.** ST11 y ST37 portan KPC-2 y NDM-1 simultáneamente.

**Porinas truncadas.** Los clones mayoritarios acumulan truncaciones de porina
junto a la carbapenemasa (`ompK36_S139WfsTer2` en ST45, `ompK35_W45Ter` en
ST5688), combinación que eleva el nivel de resistencia.

**Convergencia resistencia-virulencia.** SRR26291064 (ST147, KL64) combina
puntaje de virulencia 3, carbapenemasa y 25 genes de resistencia.

## Arquitectura

![Reglas del pipeline](docs/rulegraph.svg)

| Etapa | Herramienta |
|---|---|
| QC y recorte de lecturas | fastp |
| Ensamblaje | Shovill (SKESA) |
| Métricas de ensamblaje | QUAST |
| Resistencia y virulencia | AMRFinderPlus (`--organism Klebsiella_pneumoniae --plus`) |
| Tipificación MLST | mlst (esquema autodetectado) |
| Especie, cápsula, virulencia | Kleborate v3 (`--preset kpsc`) |
| Reporte agregado | MultiQC |
| Almacenamiento y consultas | PostgreSQL 16 |

## Cómo correrlo

Requisitos: Docker, Miniforge, y unos 40 GB de disco.

```bash
git clone https://github.com/leorosas7777/Assemble-ResistanceProject.git
cd Assemble-ResistanceProject

mamba env create -f environment.yml
mamba activate p2-amr

cp .env.example .env          # ajusta la contraseña
docker compose up -d          # PostgreSQL con el esquema aplicado

./scripts/download_all.sh     # descarga los FASTQ desde ENA
snakemake --cores 4 --sdm conda -s workflow/Snakefile
```

Las consultas de vigilancia viven en `sql/queries/`:

```bash
for q in sql/queries/*.sql; do
  docker compose exec -T db psql -U amr -d amr_surveillance < "$q"
done
```

## Decisiones de diseño

**Snakemake en vez de Nextflow.** La referencia del campo
([Bactopia](https://doi.org/10.1128/mSystems.00190-20)) está escrita en
Nextflow; este proyecto reimplementa el enfoque en Snakemake con reglas
propias en lugar de ensamblar módulos existentes.

**SKESA en vez de SPAdes.** SPAdes agotaba la memoria disponible (6 GB) al
construir el índice de extensión. SKESA está diseñado para aislados
bacterianos, usa menos memoria y es varias veces más rápido. Es el ensamblador
del pipeline de Pathogen Detection de NCBI.

**Esquema de MLST autodetectado.** Forzar `kpneumoniae` habría ocultado los
15 aislados que no son *K. pneumoniae*.

**Trazabilidad en la base.** Cada hallazgo guarda la versión de la base de
AMRFinderPlus y el identificador de corrida, de modo que los resultados son
reproducibles y comparables entre ejecuciones.

**Una tabla para resistencia, estrés y virulencia.** AMRFinderPlus emite los
tres tipos en el mismo formato; separarlos en tablas distintas habría
duplicado estructura sin ganancia.

## Limitaciones

- La fecha disponible en los metadatos públicos es solo el año, por lo que el
  análisis temporal tiene resolución anual.
- Un aislado quedó sin tipificación por Kleborate al caer fuera del complejo
  *K. pneumoniae*.
- Las observaciones de policlonalidad se basan en MLST; confirmarlas requeriría
  un análisis filogenético basado en SNPs.
- La asociación entre genes de resistencia y elementos móviles es una hipótesis
  derivada de la distribución clonal, pendiente de verificar por localización
  en contigs (trabajo en curso).

## Validación

Los genes de carbapenemasa detectados (KPC-2, NDM-1, IMP-74) coinciden con los
reportados en la publicación original del BioProject, al igual que el cambio de
carbapenemasa dominante a partir de 2017.

## Stack

Snakemake 9 · conda/mamba · Docker · PostgreSQL 16 · GitHub Actions · Python
