import os
import sys
import re
import ast
from orchestration.utils.logging_utils import log
from collections import defaultdict
import yaml


def get_model_name(file_path: str) -> str:
    model_name = os.path.basename(file_path).replace('.sql', '')
    return model_name


def get_sql_content_from_file(file_path: str) -> str:
    with open(file_path, 'r') as f:
        file_lines = f.readlines()
        file_lines = [line.replace('\n', '') for line in file_lines]
        sql_content = ' '.join(file_lines[1:]).replace('--noqa', '').replace('  ', ' ')
        return sql_content


def extract_feature_name(sql_content: str) -> str | None:
    feature_name_pattern = r"\b[a-zA-Z_]\w*\.feature_name\s*=\s*(['\"])(.*?)\1"
    match = re.search(feature_name_pattern, sql_content, re.IGNORECASE)
    if match:
        return match.group(2)
    return None


def check_model_name_valid(file_path, sql_content: str) -> bool:
    if get_model_name(file_path) == 'int_pdh_feature_background_checks_types'\
            or get_model_name(file_path) == 'int_pdh_feature_integrations'\
            or get_model_name(file_path) == 'int_pdh_feature_deel_engage_modules_enablement':
        return True
    model_name = get_model_name(file_path)
    feature_name = extract_feature_name(sql_content)
    return model_name == f"int_pdh_feature_{feature_name}"


def check_incremental(sql_content: str) -> bool:
    incremental_pattern = r"materialized\s*=\s*['\"]incremental['\"]"
    return bool(re.search(incremental_pattern, sql_content, re.IGNORECASE))


def check_tag(sql_content: str) -> bool:
    tags_pattern = r"tags\s*=\s*(\[[^\]]*\])"
    match = re.search(tags_pattern, sql_content, re.IGNORECASE)
    if match:
        tags = ast.literal_eval(match.group(1))
        if 'product_data_hub' in tags:
            return True
    return False


def check_cluster_by(sql_content: str) -> bool:
    cluster_by_pattern = r"cluster_by\s*=\s*\[\s*['\"]reporting_date['\"]\s*(?:,\s*['\"].*?['\"]\s*)*\]"
    return bool(re.search(cluster_by_pattern, sql_content, re.IGNORECASE))


def check_inner_join_int_product_features(sql_content: str) -> bool:
    pattern = (r"inner join\s*\{\{\s*ref\(\s*['\"]int_product_features['\"]\s*\)\s*\}\}\s+as\s+pf\s+on\s+pf\."
               r"feature_name")
    return bool(re.search(pattern, sql_content, re.IGNORECASE))


def check_surrogate_key(sql_content: str) -> bool:
    pattern = (
        r"\{\{\s*dbt_utils\.generate_surrogate_key\s*\(\s*\[\s*"
        r"['\"]reporting_date['\"]\s*,\s*['\"]organization_id['\"]\s*,\s*"
        r"['\"]feature_name['\"]\s*,\s*['\"]metric_category['\"]\s*"
        r"\]\s*\)\s*\}\}\s+as\s+unique_key\s*,"
    )
    return bool(re.search(pattern, sql_content, re.IGNORECASE))


def check_spine_cte(sql_content: str) -> bool:
    pattern = (
        r"with\s+spine\s+as\s*\(\s*select\s+\*\s+from\s+\{\{\s*ref\(\s*['\"]int_pdh_daily_organization_spine"
        r"['\"]\s*\)\s*\}\}\s*"
        r"{%\s*if\s+is_incremental\(\)\s*%}\s*where\s+reporting_date\s*>=\s*\(.*?\)\s*{%\s*endif\s*%}"
    )
    return bool(re.search(pattern, sql_content, re.IGNORECASE))


def check_from_spine(sql_content: str) -> bool:
    pattern = r"from\s+spine"
    return bool(re.search(pattern, sql_content, re.IGNORECASE))


def check_pdh_sql_files(file_path: str) -> list[str]:
    errors = []
    sql_content = get_sql_content_from_file(file_path)
    if not check_model_name_valid(file_path=file_path, sql_content=sql_content):
        errors.append(
            "The following files' names do not match the feature name. Name should be int_pdh_feature_<feature_name>: ")
    if not check_incremental(sql_content):
        errors.append("The following files are not incremental. "
                      "Use the generate_pdh_files CLI command to see an example of valid surrogate key")
    if not check_tag(sql_content):
        errors.append("The following files do not have the product_data_hub tag. "
                      "Use the generate_pdh_files CLI command to see an example of valid surrogate key")
    if not check_cluster_by(sql_content):
        errors.append("The following files do have the cluster by reporting_date. "
                      "Use the generate_pdh_files CLI command to see an example of valid surrogate key")
    if not check_inner_join_int_product_features(sql_content):
        errors.append("The following files don't have an inner join with int_product_features. "
                      "Use the generate_pdh_files CLI command to see an example of valid surrogate key")
    if not check_surrogate_key(sql_content):
        errors.append(
            "The following files do have a valid surrogate key. "
            "Use the generate_pdh_files CLI command to see an example of valid surrogate key")
    if not check_spine_cte(sql_content):
        errors.append(
            "The following files do have a valid spine CTE. "
            "Use the generate_pdh_files CLI command to see an example of spine CTE")
    if not check_from_spine(sql_content):
        errors.append(
            "The following files do not select from the spine CTE. "
            "Use the generate_pdh_files CLI command to see an example correct usage of spine CTE")
    return errors


def check_pdh_yml_files(file_path: str) -> list[str]:
    errors = []
    with open(file_path, 'r') as file:
        yml_content = yaml.safe_load(file)
    columns_check = [{'name': 'unique_key', 'data_type': 'string', 'data_tests': ['unique', 'not_null']},
                     {'name': 'reporting_date', 'data_type': 'date'},
                     {'name': 'organization_id', 'data_type': 'string'},
                     {'name': 'feature_category', 'data_type': 'string'},
                     {'name': 'feature_name', 'data_type': 'string', 'tests': [
                         {'relationships': {'to': "ref('int_product_features')", 'field': 'feature_name'}}]},
                     {'name': 'metric_category', 'data_type': 'string', 'tests': [
                         {'relationships': {'to': "ref('stg_data_team__feature_metric_types')",
                                            'field': 'metric_category'}}]},
                     {'name': 'metric_name', 'data_type': 'string'},
                     {'name': 'metric_value', 'data_type': 'numeric(38, 6)'},
                     {'name': 'feature_metric_status', 'data_type': 'string'},
                     {'name': 'is_observed', 'data_type': 'boolean'}]
    yml_columns = yml_content.get('models')[0].get('columns')

    if yml_columns != columns_check:
        errors.append("The following files do not have the correct declared columns in the yml file. \n"
                      "Use the generate_pdh_files CLI command generate a valid yml file for the model.")
    return errors


def check_list_pdh_models(pdh_models):
    model_issues = defaultdict(list)
    message = ""

    for file in pdh_models:
        file_path_check = 'dbt/models/transformation/intermediate/core/product_data_hub/features/'
        if file.endswith('.sql') and file_path_check in file:
            if '/' in file.split(file_path_check)[1]:
                errors = check_pdh_sql_files(file_path=file)
                if errors:
                    for error in errors:
                        model_issues[error].append(file)

        if (file.endswith('.yml') and file_path_check in file):
            if not file.split(file_path_check)[1].startswith('_model_descriptions/'):
                errors = check_pdh_yml_files(file_path=file)
                if errors:
                    for error in errors:
                        model_issues[error].append(file)

    if model_issues:
        issue_messages = []
        for issue, files in model_issues.items():
            issue_message = f"\n\n{issue}:\n```\n    - " + "\n    - ".join(files) + "\n```"
            issue_messages.append(issue_message)

        issue_output = "".join(issue_messages)
        message += issue_output
        log.error(message)
        sys.exit(1)
    else:
        log.info("No dbt configuration issues found.")


if __name__ == "__main__":
    changed_files_str = os.environ.get("CHANGED_FILES")

    if changed_files_str is None and len(sys.argv) > 1:
        changed_files_str = sys.argv[1]

    if changed_files_str:
        changed_files = changed_files_str.split()
        check_list_pdh_models(pdh_models=changed_files)

    else:
        log.error(
            "No changed files provided. Please set CHANGED_FILES env var or pass as command-line argument."
        )
        sys.exit(1)
