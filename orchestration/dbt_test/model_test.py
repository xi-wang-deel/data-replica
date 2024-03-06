import json
import logging

from snowflake_utils import snowflake_connection, clone_db_for_pull_request
from dbt_utils import update_dbt_profile, set_db_env_variables
from utils import get_pr_files, exe_cmd
from secrets import PR_NUMBER, PROD_DBS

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
        clone_db_for_pull_request()

    drop_deleted_models(dbt_deleted)
    # prep_env() -- done in workflow

    log.info("Getting models and snapshots to test")
    snapshots_str = snapshot_str(dbt_snapshots)
    models_str = model_str(dbt_models)

    if not seed_files and not models_str and not snapshots_str:
        log.info("Found no models to test. Exiting..")
        return

    dbt_cmd = """
    #!/usr/bin/env bash
    set -e
    cd dbt;
    """

    if seed_files:
        seed_str = " ".join(seed_files)
        dbt_cmd += f"dbt seed --full-refresh -s {seed_str};\n"

    if models_str or snapshots_str:
        dbt_cmd += f"dbt build -s {snapshots_str} {models_str};\n"

    log.info("Testing dbt changes")
    log.info('dbt command : ' + dbt_cmd)
    exe_cmd("dbt_test", dbt_cmd)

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
    log.info("Prepping environment")

    update_dbt_profile("./dbt/profiles.yml", DB_PREFIX)
    set_db_env_variables(DB_PREFIX)

    env_cmd = """
    #!/usr/bin/env bash
    set -e
    cd dbt; dbt clean; dbt deps; dbt compile;
    """
    exe_cmd("env.sh", env_cmd)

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
            snapshot_names.append(node.replace("snapshot.snowflake.", "") + "+")

    return " ".join(snapshot_names)


def model_str(models: list) -> str:
    """
    Write a file containig the dbt run and test conmmands
    """
    if not models:
        return ""

    dbt_models = [model + "+" for model in models]  # + to run downstream deps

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


if __name__ == "__main__":
    main()
