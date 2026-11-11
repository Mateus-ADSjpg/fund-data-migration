# Fund Data Migration: Legacy DW → Lakehouse

🇧🇷 [Leia em português](README.pt-BR.md)

> 🚧 Work in progress

## The problem
<!-- One paragraph: a company has a legacy data warehouse and needs to move it to a Lakehouse without losing or changing any number. -->

## Architecture
<!-- Diagram (docs/images/architecture.png) -->

## Data
<!-- CVM public data: daily fund reports + fund registry. Volume, period, granularity. -->

## Pipeline
<!-- legacy (PostgreSQL) → extract → bronze → silver → gold → reconciliation -->

## Reconciliation results
<!-- Table: source vs target (row counts, sums, missing keys) -->

## How to run
<!-- Step by step -->

## Roadmap
- [ ] v1: Databricks (Spark, Delta Lake, Unity Catalog, Jobs)
- [ ] v2: Local (Docker, Airflow)
- [ ] v3: AWS (S3, Glue, Athena, Terraform)

## What I learned
<!-- Problems found and how I solved them -->
