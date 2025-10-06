import json
import os
import sys
from orchestration.utils.logging_utils import log


MANIFEST_PATH = "dbt/target/manifest.json"
with open(MANIFEST_PATH, "r") as file:
    MANIFEST = json.load(file)


def get_db_and_dir():
    """
    Retrieves the database and directory information for each node and source in the MANIFEST.

    Returns:
        dict: A dictionary containing the database, directory, and whether the node is a source for each unique_id.
              The keys are the unique_ids and the values are dictionaries with the following keys:
              - "db" (str): The database name.
              - "file_dir" (str): The directory path.
              - "is_source" (bool): Whether the node is a source or not.
    """
    node_details = {}
    nodes = MANIFEST["nodes"].values()
    sources = MANIFEST["sources"].values()
    for node in nodes:
        file_parts = node["original_file_path"].split(os.sep)
        file_dir = os.sep.join(file_parts[1:2])
        node_details[node["unique_id"]] = {
            "db": node["database"].lower().split("_")[-1],
            "file_dir": file_dir,
            "is_source": False,
        }

    for source in sources:
        file_parts = source["original_file_path"].split(os.sep)
        file_dir = os.sep.join(file_parts[1:2])
        node_details[source["unique_id"]] = {
            "db": source["database"].lower(),
            "file_dir": file_dir,
            "is_source": True,
        }

    return node_details


def dbt_model_reference_test(changed_files: list):
    """
    Tests that models only reference models from allowed DBs.

    Args:
        changed_files (list): A list of files that have been changed.

    Returns:
        None
    """
    valid_model_db_referencing_map = {
        # the key is the dbt folder and the value is a list of all DBs model in the folder can ref
        "analytics": ["transformation", "analytics"],
        "outbound_integrations": ["analytics", "transformation"],
        "data_science": ["data_science", "analytics", "transformation"],
        "people_analytics": ["people_analytics", "analytics", "transformation", "raw", "ashby_data_share",
                             "reporting", "people_analytics_raw"],
    }
    invalid_model_db_referencing_map = {
        # the key is the db on focus and the value is a list of all DBs model in the folder cannot ref
        "transformation": ["data_science", "analytics", "people_analytics", "outbound_integrations"],
        "outbound_integrations": ["outbound_integrations"],
    }
    model_dir_referencing_map = {
        # the key is the target folder inside dbt folder and value is a list of all dbt folders models can ref
        "reporting": ["reporting"],
    }
    model_dbt_dir_referencing_map = {
        # the key is the target DB and value is a list of all directories the DB can ref
        "outbound_integrations": ["reporting"],
        "data_science": ["reporting"],
    }
    wrong_model_refs = {}
    message = ""

    for file in changed_files:
        if file.startswith("dbt/models") and file.endswith(".sql"):
            parts = file.split(os.sep)
            file_path_db = os.sep.join(parts[2:3])
            allowed_db_refs = valid_model_db_referencing_map.get(file_path_db, [])
            invalid_db_refs = invalid_model_db_referencing_map.get(file_path_db, [])
            allowed_dir_refs = model_dir_referencing_map.get(file_path_db, [])
            allowed_db_dir_refs = model_dbt_dir_referencing_map.get(file_path_db, [])
            node_dtl = get_db_and_dir()
            wrong_refs = []
            nodes = MANIFEST["nodes"].values()
            for node in nodes:
                if node["original_file_path"] == file[4:]:
                    refs = node["depends_on"]["nodes"]
                    for ref in refs:
                        ref_dir = node_dtl[ref]["file_dir"]

                        if (ref_dir in model_dir_referencing_map
                                and ref_dir not in allowed_dir_refs
                                and ref_dir not in allowed_db_dir_refs):
                            wrong_refs.append(f"{ref.split('.')[-1]} - comes from {ref_dir.upper()} folder\n")
                            continue

                        ref_db = node_dtl[ref]["db"]
                        if (
                            file_path_db in valid_model_db_referencing_map and ref_db not in allowed_db_refs
                        ) or (
                            file_path_db in invalid_model_db_referencing_map and ref_db in invalid_db_refs
                        ):
                            wrong_refs.append(f"{ref.split('.')[-1]} - comes from {node_dtl[ref]['db'].upper()} DB\n")

            if wrong_refs:
                wrong_model_refs[file] = wrong_refs

    if wrong_model_refs:
        wrong_model_refs_sorted = dict(sorted(wrong_model_refs.items()))
        wmr_message = "\n\nThe following models have `invalid model references`:\n"
        wmr_message += "```"
        for model, dbs in wrong_model_refs_sorted.items():
            wmr_message += f"\n   - {model}\n"
            for db in dbs:
                wmr_message += f"       - {db}"
        wmr_message += "```"
        message += wmr_message
        log.error(wmr_message)
        sys.exit(1)
    else:
        log.info("All changed models reference models from allowed DBs")


if __name__ == "__main__":
    changed_files_str = os.environ.get("CHANGED_FILES")
    if changed_files_str is None and len(sys.argv) > 1:
        changed_files_str = sys.argv[1]

    if changed_files_str:
        changed_files = changed_files_str.split()
        dbt_model_reference_test(changed_files=changed_files)
    else:
        log.error(
            "No changed files provided. Please set CHANGED_FILES env var or pass as command-line argument.")
        sys.exit(1)
