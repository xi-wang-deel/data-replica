import logging
import json
from copy import deepcopy

from deel_custom_packages.utils.aws_utils import S3Interface
from airflow.providers.amazon.aws.hooks.s3 import S3Hook

from airflow.models import Variable

TABLES_CONFIG = {
    "metadata": False,
    "nodes": True,
    "sources": True,
    "macros": True,
    "docs": True,
    "exposures": True,
    "groups": True,
    "selectors": True,
    "disabled": False,
    "parent_map": True,
    "child_map": True,
    "group_map": True,
}


def get_columns_list(data: dict):
    columns = set()
    for table, value in data.items():
        for column in value.keys():
            columns.add(column)
    return columns


def parse_json_file(data: dict, table_name: str, invocation_id: str):
    parsed_json = []
    if table_name in ["parent_map", "child_map", "group_map"]:
        for key, value in data.items():
            for val in value:
                temp_dict = {}
                temp_dict["json_key"] = deepcopy(key)
                temp_dict["value"] = deepcopy(val)
                temp_dict["invocation_id"] = invocation_id
                parsed_json.append(deepcopy(temp_dict))
    elif table_name in ["disabled"]:
        for key, value in data.items():
            for val in value:
                temp_dict = {}
                temp_dict["json_key"] = deepcopy(key)
                for k2, v2 in val.items():
                    temp_dict[k2] = deepcopy(v2)
                    temp_dict["invocation_id"] = invocation_id
                parsed_json.append(deepcopy(temp_dict))

    elif TABLES_CONFIG[table_name] is True:
        for key, value in data.items():
            temp_dict = {}
            for k2, v2 in value.items():
                temp_dict[k2] = deepcopy(v2)
            temp_dict["json_key"] = deepcopy(key)
            temp_dict["invocation_id"] = invocation_id
            parsed_json.append(deepcopy(temp_dict))

    else:
        parsed_json = [data]
    jsonl_data = "\n".join(json.dumps(obj) for obj in parsed_json)

    return jsonl_data


log = logging.getLogger("airflow.task")


def parse_manifest():
    s3_hook = S3Interface()
    s3_path = "airflow/dags/dbt/target"
    target_path = "staging/manifest/"
    file_name = "manifest.json"
    bucket_name = Variable.get("s3_bucket", None)

    file_content = s3_hook.read(folder_name=s3_path, file_name=file_name)
    json_data = json.loads(file_content)
    log.info("Manifest Downloaded")
    invocation_id = json_data["metadata"]["invocation_id"]
    hook = S3Hook()
    jsonl_dict = {}
    for key, value in json_data.items():
        if key in TABLES_CONFIG:
            log.info(f"Processing Table: {key}")
            jsonl_dict[key] = parse_json_file(value, key, invocation_id)
            log.info(f"Uploading File: {key}")
            hook.load_string(
                jsonl_dict[key], target_path + key + ".json", bucket_name, True
            )
