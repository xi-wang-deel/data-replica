import os
import json
import logging
import boto3
from orchestration.utils.snowflake_utils import snowflake_connection, create_empty_dbs
from orchestration.utils.dbt_utils import set_db_env_variables
from orchestration.utils.github_utils import get_pr_files, exe_cmd, get_pr_labels
from orchestration.utils.secrets import PR_NUMBER, PROD_DBS

logging.basicConfig(
    level=logging.INFO, format="%(asctime)s %(name)s %(levelname)s: %(message)s"
)
log = logging.getLogger(__name__)

DB_PREFIX = f"PR{PR_NUMBER}_"


def main():
    new_files = pr_dbt_files()
    if not any(new_files):
        log.info("No dbt models or snapshots to test. Exiting..")
        exit()

    dbt_models, dbt_snapshots, dbt_deleted, seed_files, adhoc = new_files

    if not adhoc:
        create_empty_dbs()

    drop_deleted_models(dbt_deleted)
    prep_env()

    log.info("Getting models and snapshots to test")
    snapshots_str = snapshot_str(dbt_snapshots)
    models_str = model_str(dbt_models)

    if not seed_files and not models_str and not snapshots_str:
        log.info("Found no models to test. Exiting..")
        return

    dbt_cmd = ""
    prod_manifest = f"{os.getenv('DBT_PROFILES_DIR')}/prod_manifest"
    log.info("Downloading Prod Manifest...")
    download_s3_file(
        s3_key="airflow/dags/dbt/target/manifest.json",
        file_path=f"{prod_manifest}/manifest.json",
    )

    if seed_files:

        # temporary solution to make sure that all pdh seeds are run in CI whenever any pdh seed is edited.
        # This is needed because we have the relationship tests between seeds.
        # Relationship tests require seeds to be created in the PR database.
        pdh_seeds = ['product_features_attributes', 'product_features_revenue_streams', 'revenue_streams',
                     'feature_metric_types']
        if any(seed in seed_files for seed in pdh_seeds):
            seed_files.extend(seed for seed in pdh_seeds if seed not in seed_files)

        seed_str = " ".join(seed_files)
        dbt_cmd += f"dbt seed --full-refresh -s {seed_str}; "
        dbt_cmd += f"dbt test -s {seed_str}; "
        dbt_clone = "echo 'no changed models, just seeds, skipping clone'"

    if models_str or snapshots_str:
        # first we need to clone all incremental models
        models_clone = " ".join(
            [
                m + ",config.materialized:incremental,state:old"
                for m in models_str.split(" ")
                if models_str
            ]
        )
        snapshots_clone = " ".join(
            [
                s + ",config.materialized:incremental,state:old"
                for s in snapshots_str.split(" ")
                if snapshots_str
            ]
        )
        extra_flags = ""
        extra_flags += "--full-refresh" if 7422071686 in pr_labels() else ""
        dbt_clone = f"dbt clone -s {models_clone} {snapshots_clone} --resource-types model --state {prod_manifest};"
        dbt_cmd += \
            f"dbt build {extra_flags} -s {snapshots_str} {models_str}  --defer --state {prod_manifest} --fail-fast; "

    with open(os.getenv("GITHUB_ENV"), "a") as f:
        f.write(f"DBT_CLONE_CMD={dbt_clone}\n")
        f.write(f"DBT_RUN_CMD={dbt_cmd}\n")

    return


def pr_dbt_files() -> tuple:
    """Get the dbt files from the pull request"""
    wanted = ["models", "snapshots"]
    seed_file, adhoc = [], False
    dbt_models, dbt_snapshots, dbt_deleted = [], [], []

    files = get_pr_files(["dbt", "airflow"])
    if not files:
        return

    for file in files["dbt"]:
        file_parts = file["filename"].split("/")

        if file["status"] == "removed":
            if file_parts[1] in wanted and file_parts[-1][-4:] == ".sql":
                dbt_deleted.append("'" + file_parts[-1][:-4].upper() + "'")
        else:
            if file_parts[1] in wanted and file_parts[-1][-4:] == ".sql":
                if file_parts[1] == "models":
                    dbt_models.append(file_parts[-1][:-4])
                if file_parts[1] == "snapshots":
                    dbt_snapshots.append(file_parts[-1])

            if file_parts[1] == "data" and file_parts[-1][-4:] == ".csv":
                seed_file.append(file_parts[-1][:-4])

    for file in files["airflow"]:
        if file["status"] == "removed":
            continue

        if (
                len(file["filename"].split("/")) > 3
                and file["filename"].split("/")[3] == "adhoc"
                and file["filename"][-4:] == ".sql"
        ):
            adhoc = True
            break

    return dbt_models, dbt_snapshots, dbt_deleted, seed_file, adhoc


def prep_env() -> None:
    """Prep dbt env"""
    log.info("Prepping dbt environment")

    env_cmd = """
    #!/usr/bin/env bash
    set -e
    cd dbt; dbt parse;
    """
    exe_cmd("env.sh", env_cmd)
    # update_dbt_profile("./dbt/profiles.yml", DB_PREFIX) # done in github workflow
    set_db_env_variables(DB_PREFIX)

    return


def snapshot_str(snapshots: list) -> str:
    """Create a str containing the snapshots"""
    if not snapshots:
        return ""

    snapshots = set(snapshots)
    manifest_path = "./dbt/target/manifest.json"
    with open(manifest_path) as json_file:
        manifest = json.load(json_file)

    snapshot_names = []
    for node in manifest["nodes"]:
        if (
                "snapshot.snowflake." in node
                and manifest["nodes"][node]["original_file_path"].split("/")[-1]
                in snapshots
        ):
            snapshot_names.append(node.replace("snapshot.snowflake.", "") + "+1")

    return " ".join(snapshot_names)


def model_str(models: list) -> str:
    """
    Write a file containig the dbt run and test conmmands
    """
    if not models:
        return ""

    if 7427526862 in pr_labels():
        """
        by default, we run the first level children of the changed models. However if the label 7427526862
        (dbt-run-all-downstream) is set, we run all children of the changed models
        """
        dbt_models = [model + "+" for model in models]
    else:
        dbt_models = [model + "+1" for model in models]

    return " ".join(dbt_models)


def drop_deleted_models(dbt_deleted):
    """Drop removed dbt models"""
    if not dbt_deleted:
        return

    log.info(f"Dropping the following objects:\n{dbt_deleted}")

    names = ", ".join(dbt_deleted)
    sql = """
        select
            concat('drop ',
                replace(table_type, 'BASE', ''),
                ' if exists ',
                table_catalog, '.',
                table_schema, '.',
                table_name
            )
        from {db}.information_schema.tables
        where upper(table_name) in ({names})
    """

    con = snowflake_connection()
    cur = con.cursor()

    drop_qrys = list()
    for db in PROD_DBS:
        cur.execute(sql.format(db=DB_PREFIX + db, names=names))
        drop_qrys += cur.fetchall()

    [cur.execute(d[0]) for d in drop_qrys]
    con.close()

    return


def download_s3_file(s3_key, file_path, s3_bucket="deel-data", s3_file_version=None):
    """Downloads s3 bucket"""
    extra_args = None
    if s3_file_version:
        extra_args = {"VersionId": s3_file_version}
    s3 = boto3.resource("s3")
    s3.meta.client.download_file(
        Bucket=s3_bucket, Key=s3_key, Filename=file_path, ExtraArgs=extra_args
    )


def pr_labels() -> list:
    """Get PR label IDs"""
    return [label["id"] for label in get_pr_labels()]


if __name__ == "__main__":
    main()
