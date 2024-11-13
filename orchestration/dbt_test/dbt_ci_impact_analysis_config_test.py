import os
import sys
import json
from orchestration.utils.logging_utils import log
from orchestration.utils.github_utils import comment_on_pr


def validate_ci_impact_analysis_config(changed_files: list, is_ci: bool):
    """
    Validates the `custom_ci_arguments` configuration for models in the dbt project's manifest.

    Checks:
    1. Missing Keys:
       - Ensures that `impact_analysis_arguments` contains the required keys: `dimension`, `date_field`, and `metrics`.
       - Logs an error if any of these keys are missing.

    2. Dimension and Date Field Validation:
       - Validates that the `dimension` and `date_field` values exist in the model's columns.
       - Logs an error if these values are not found in the columns.

    3. Metrics Validation:
       - Validates the structure and operations in the `metrics` field.
       - Ensures that all operations are valid and that metric keys exist in the model's columns.
       - Logs an error if any operation is invalid or if any metric key is not found in the columns.

    Parameters:
    - changed_files (list): List of modified file paths.
    - is_ci (bool): Indicates if running in a CI environment. If `True`, logs errors
    and exits with code 1 if issues are found.
    """
    manifest_path = "dbt/target/manifest.json"

    yaml_files = ["yaml", "yml"]
    all_file_types = yaml_files + ["sql"]
    excluded_suffix_patterns = [
        "sources.yaml",
        "sources.yml",
        "/groups.yml",
    ]

    required_keys = {'dimension', 'date_field', 'metrics'}
    valid_metrics_operations = {'sum', 'count_distinct', 'count', 'avg', 'min', 'max', 'median'}

    message = ""

    if not os.path.exists(manifest_path):
        log.info("No manifest file present.")
        return

    with open(manifest_path, "r") as file:
        manifest = json.load(file)

    model_info_list = []

    for node in manifest["nodes"].values():
        impact_analysis_arguments = node['meta'].get('impact_analysis_arguments')
        if impact_analysis_arguments:
            columns = node.get('columns', {})
            column_names = [col.lower() for col in columns.keys()]
            model_info = {
                'node_name': node["name"],
                'columns': column_names,
                'impact_analysis_arguments': impact_analysis_arguments
            }
            model_info_list.append(model_info)

    processed_files = []  # add processed files to avoid duplicates in message
    incorrect_meta_config = []

    for file in changed_files:
        if (
            file.endswith(tuple(all_file_types))
            and not file.endswith(tuple(excluded_suffix_patterns))
        ):
            if file.endswith(".sql"):
                base_name = os.path.basename(file).replace(".sql", "")
            else:
                base_name = os.path.splitext(os.path.basename(file))[0]

            if base_name in processed_files:
                continue

            model_info = next((item for item in model_info_list if item['node_name'] == base_name), None)

            if model_info:
                errors = []

                impact_analysis_arguments = model_info['impact_analysis_arguments']

                # check for missing keys
                missing_keys = required_keys - impact_analysis_arguments.keys()
                if missing_keys:
                    errors.append(f"Missing keys in `impact_analysis_arguments`: {missing_keys}")

                # validate 'dimension' and 'date_field'
                dimension = impact_analysis_arguments.get('dimension', '').lower()
                date_field = impact_analysis_arguments.get('date_field', '').lower()

                if dimension and dimension not in model_info['columns']:
                    errors.append(f"Dimension value `{dimension}` not in columns")

                if date_field and date_field not in model_info['columns']:
                    errors.append(f"Date_field value `{date_field}` not in columns")

                # validate 'metrics'
                metrics = impact_analysis_arguments.get('metrics')
                if not isinstance(metrics, dict):
                    errors.append(f"Invalid 'metrics' structure in `impact_analysis_arguments`: {metrics}")
                else:
                    for key, operation in metrics.items():
                        if operation not in valid_metrics_operations:
                            error_message = (
                                f"Invalid operation '{operation}' "
                                f"for metric '{key}' in impact_analysis_arguments"
                            )
                            errors.append(error_message)
                        elif key.lower() != 'all_numeric_columns' and key.lower() not in model_info['columns']:
                            error_message = (
                                f"Metric key '{key.lower()}' not in columns"
                            )
                            errors.append(error_message)

                # validate thresholds
                thresholds = impact_analysis_arguments.get('thresholds')
                if thresholds:
                    for key, value in thresholds.items():
                        try:
                            # Try to convert value to a number (float)
                            float(value)
                        except ValueError:
                            errors.append(f"Threshold value for '{key}' cannot be converted to a number")

                if errors:
                    incorrect_meta_config.append({
                        'model': base_name,
                        'errors': errors
                    })

                processed_files.append(base_name)

    if incorrect_meta_config:
        errors_str = (
            "\n\nThe following models have `impact_analysis_arguments` configuration issues:\n"
            "```"
        )
        for info in incorrect_meta_config:
            node_name = info['model']
            errors = "\n      - ".join(info['errors'])
            errors_str += (
                f"\n   - {node_name}\n"
                f"      - {errors}\n"
            )
        errors_str += "```"

        log.error(errors_str)
        message += errors_str
        if is_ci:
            comment_on_pr(comment_body=message)
        sys.exit(1)
    else:
        log.info("No issues found with `impact_analysis_arguments` configuration.")


if __name__ == "__main__":
    changed_files_str = os.environ.get("CHANGED_FILES")
    if changed_files_str is None and len(sys.argv) > 1:
        changed_files_str = sys.argv[1]

    if changed_files_str:
        changed_files = changed_files_str.split()
        is_ci = os.environ.get("CI", "false").lower() == "true"
        validate_ci_impact_analysis_config(changed_files=changed_files, is_ci=is_ci)
    else:
        log.error(
            "No changed files provided. Please set CHANGED_FILES env var or pass as command-line argument.")
        sys.exit(1)
