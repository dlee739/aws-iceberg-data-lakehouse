#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 s3://<scripts-bucket>" >&2
  exit 1
fi

DEST_BUCKET_URI="$1"

echo "Uploading Glue scripts to $DEST_BUCKET_URI ..."

aws s3 cp terraform/assets/landing_etl_jobs/batch_ingress.py "$DEST_BUCKET_URI/batch_ingress.py"
aws s3 cp terraform/assets/landing_etl_jobs/json_ingress.py "$DEST_BUCKET_URI/json_ingress.py"
aws s3 cp terraform/assets/transform_etl_jobs/batch_transform.py "$DEST_BUCKET_URI/batch_transform.py"
aws s3 cp terraform/assets/transform_etl_jobs/json_transform.py "$DEST_BUCKET_URI/json_transform.py"
aws s3 cp terraform/assets/transform_etl_jobs/ratings_to_iceberg.py "$DEST_BUCKET_URI/ratings_to_iceberg.py"
# Optional alter table job
if [[ -f terraform/assets/alter_table_job/alter_ratings_table.py ]]; then
  aws s3 cp terraform/assets/alter_table_job/alter_ratings_table.py "$DEST_BUCKET_URI/alter_ratings_table.py"
fi

echo "Done."

