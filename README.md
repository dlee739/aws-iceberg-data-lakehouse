# AWS Iceberg Data Lakehouse (Glue + Athena)

Build a simple, production‑style lakehouse on AWS using Apache Iceberg for table format, AWS Glue for ingestion and batch transforms, and Athena for interactive queries. Data lands in S3 from two sources (RDS MySQL and JSON files), is transformed into curated datasets, and persisted as Iceberg tables for analytics.

![Architecture](images/Datalakehouse.png)

## Features
- AWS Glue jobs for RDS ingestion, JSON ingestion, schema enforcement, and Iceberg upserts
- Apache Iceberg tables registered in AWS Glue Catalog
- Athena queries over curated and Iceberg tables
- Terraform IaC for Glue jobs, connections, and configuration

## Tech Stack
- AWS Glue 4.0 (PySpark), Apache Iceberg, AWS Lake Formation, Amazon Athena, Amazon S3
- Terraform for IaC

## Prerequisites
- AWS account with permissions for Glue, IAM, Lake Formation, S3, and VPC access
- S3 buckets:
  - Data lake bucket (e.g., `lee1579-<account>-<region>-data-lake`)
  - Scripts bucket (e.g., `lee1579-<account>-<region>-scripts`)
  - Optional: source JSON bucket if using a separate raw bucket
- RDS MySQL instance accessible to Glue (e.g., sample "classicmodels" DB)
- Tools installed: `awscli`, `terraform` (v1.5+)

## Configuration
Provide Terraform variables via environment variables (example below) or a `terraform/terraform.tfvars` file.

Required variables (names align with `terraform/variables.tf`):
- `TF_VAR_project` (e.g., `lee1579`)
- `TF_VAR_region` (e.g., `us-east-1`)
- `TF_VAR_data_lake_name`, `TF_VAR_scripts_bucket_name`, `TF_VAR_source_data_lake_name`
- `TF_VAR_source_host`, `TF_VAR_source_database`, `TF_VAR_source_username`, `TF_VAR_source_password`
- `TF_VAR_curated_db_name` (e.g., `curated_zone`)
- `TF_VAR_curated_db_ratings_table` (e.g., `ratings`)
- `TF_VAR_curated_db_ml_table` (e.g., `ratings_for_ml`)

You can use `scripts/setup.sh` as a starting point and adjust values for your account.

## Deploy
```
cd terraform
terraform init
terraform plan
terraform apply
```

Sync Glue scripts to your scripts bucket:
```
./scripts/sync_scripts.sh s3://<your-scripts-bucket>
```

## Run the Pipeline
Trigger jobs from AWS Glue → Jobs:
- `${project}-rds-ingestion-etl-job` → loads MySQL tables into `s3://<data-lake>/landing_zone/rds/<table>`
- `${project}-bucket-ingestion-etl-job` → ingests JSON ratings into `s3://<data-lake>/landing_zone/json/ratings`
- `${project}-csv-transformation-job` → writes curated Parquet to `s3://<data-lake>/curated_zone/<table>`
- `${project}-ratings-transformation-job` → builds ML‑ready table
- `${project}-ratings-to-iceberg-job` → upserts latest ratings into Iceberg table in Glue Catalog

## Query with Athena
Connect Athena to `AwsDataCatalog` and run sample queries from `examples/athena/queries.sql`, e.g.:
```
SELECT * FROM curated_zone.ratings_for_ml LIMIT 10;

SELECT productcode, AVG(productrating) AS avg_rating
FROM curated_zone.ratings
GROUP BY 1
ORDER BY 2 DESC
LIMIT 20;
```

## Costs and Cleanup
Running Glue and Athena incurs costs. When finished:
```
cd terraform
terraform destroy
```

## Notes
- Some infrastructure (S3 buckets, RDS) is assumed to exist and be reachable from Glue as configured.

