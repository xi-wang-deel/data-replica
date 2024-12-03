import os
import pandas as pd
import json
import logging
from jinja2 import Template
from orchestration.utils.logging_utils import log
from orchestration.utils.github_utils import comment_on_pr
from orchestration.utils.snowflake_utils import execute_query


def parse_ci_impact_analysis_config():
    """
    Parses the dbt manifest file to find models and their dependencies.
    Checks if a model or any of its dependencies are in changed files and gathers metadata if true.

    Parameters:
    - changed_files (list): A list of files that have changed in the current context.

    Returns:
    - models_w_args_list (list): A list of unique model names containing the 'impact_analysis_arguments'.
    - models_impact_analysis_arguments (list): A list of unique dictionaries with model details and
      'impact_analysis_arguments' for each model with changes or dependencies in `changed_files`.
    """
    manifest_path = "dbt/target/manifest.json"
    if not os.path.exists(manifest_path):
        log.info("No manifest file present.")
        return [], []

    with open(manifest_path, "r") as file:
        manifest = json.load(file)

    models_impact_analysis_arguments = []
    models_w_args_list = []
    processed_models = set()

    for node_name, node in manifest["nodes"].items():
        meta = node.get("config", {}).get("meta", {})
        if "impact_analysis_arguments" not in meta:
            continue

        model_name = node_name.split(".")[-1]
        dependencies = [dep.split(".")[-1] for dep in node.get("depends_on", {}).get("nodes", [])]
        # Check if the model or any dependency model exactly match any changed model
        model_in_changed_files = model_name in changed_sql_files
        dependency_in_changed_files = any(
            dep_file == file for dep_file in dependencies for file in changed_sql_files)

        if (model_in_changed_files or dependency_in_changed_files) and model_name not in processed_models:
            # Mark the model as processed
            processed_models.add(model_name)

            # Store model information and impact analysis arguments
            model_info = {
                "model": node["name"],
                "schema": node["schema"],
                "database": node["database"],
                "impact_analysis_arguments": meta["impact_analysis_arguments"]
            }
            models_impact_analysis_arguments.append(model_info)
            models_w_args_list.append(node["name"])

    return models_w_args_list, models_impact_analysis_arguments


def execute_snowflake_query(query, return_type="dataframe"):
    """
    Executes a Snowflake SQL query and returns the results in the specified format.

    Arguments:
    query (str): The SQL query to be executed.
    return_type (str, optional): Format of the result ("dataframe" or "array"). Default is "dataframe".
    """
    logging.getLogger('snowflake.connector').setLevel(logging.ERROR)

    try:
        df = pd.DataFrame(execute_query(query=query, returns_results=True))
        if return_type == "array":
            return df.values.flatten().tolist()  # converts to a list
        else:
            return df  # returns the DataFrame by default
    except Exception as e:
        log.error(f"Failed to execute query: {e}")
        log.info(query)
        raise


def run_impact_analysis(changed_models: list, model_arguments: list, is_ci: bool):
    """
    Performs impact analysis on Snowflake tables, comparing the original and modified versions.

    This function compares the data between the old and modified versions of models based on
    the configured 'impact_analysis_arguments' and identifies significant differences.

    Steps:
    1. Generate and execute a SQL query to compare the schema of the original and modified tables,
       identifying matching columns with specific data types.
    2. Use the matching columns to generate and execute a SQL query that compares aggregated data
       between the original and modified tables over the last 6 months.
    3. Analyze the results to identify columns with significant differences in their data.
    4. Log the comparison results, including the number of matching columns and any significant differences.
    5. Summarize the comparison results and post a comment on the pull request.
    """

    # enter keywords for mapping production databases
    keywords = ["PEOPLE_ANALYTICS", "OUTBOUND_INTEGRATIONS", "ANALYTICS", "TRANSFORMATION"]

    for item in model_arguments:
        model = item['model']
        if model in changed_models:
            database = None
            dynamic_db = item['database']

            # check if any keyword is part of the database value
            for keyword in keywords:
                if keyword.lower() in item['database'].lower():
                    database = keyword
                    break  # stop checking once a match is found

            schema = item['schema']
            dimension = item['impact_analysis_arguments']['dimension']
            date_field = item['impact_analysis_arguments']['date_field']
            thresholds = item['impact_analysis_arguments'].get('thresholds')
            metrics = item['impact_analysis_arguments']['metrics']
            metrics_keys_str = ', '.join(f"'{key}'" for key in metrics.keys())
            schema_comparison_query = Template(
                """
                with old_table as (
                    select
                        table_catalog as table_catalog_old,
                        table_schema as table_schema_old,
                        column_name as column_name_old,
                        ordinal_position as ordinal_position_old,
                        data_type as data_type_old
                    from {{ database }}.information_schema.columns
                    where table_name ilike '{{ model }}'
                ),
                new_table as (
                    select
                        table_catalog as table_catalog_new,
                        table_schema as table_schema_new,
                        column_name as column_name_new,
                        ordinal_position as ordinal_position_new,
                        data_type as data_type_new,
                        concat(table_catalog_new, '.', table_schema_new, '.', column_name_new) as table_name_new
                    from {{ dynamic_db }}.information_schema.columns
                    where table_name ilike '{{ model }}'
                ),
                joined_data as (
                    select
                        old_table.*,
                        new_table.*
                    from old_table
                    full outer join new_table
                        on old_table.column_name_old = new_table.column_name_new
                ),
                fields_with_testing_status as (
                    select
                        lower(coalesce(column_name_old, column_name_new)) as column_name_new,
                        data_type_new,
                        case
                            when column_name_new = column_name_old and data_type_new = data_type_old
                                then 'match_and_tested'
                            else 'skipped'
                        end as status
                    from joined_data
                    where column_name_new is not null
                )
                select column_name_new
                from fields_with_testing_status
                where
                    {% if metrics_keys_str == "'all_numeric_columns'" %}
                        lower(data_type_new) in ('number', 'float')
                    {% else %}
                        column_name_new in ({{ metrics_keys_str }})
                    {% endif %}
                    and status = 'match_and_tested';
                """
            )
            rendered_schema_comparison_query = schema_comparison_query.render(
                dynamic_db=dynamic_db,
                model=model,
                database=database,
                metrics_keys_str=metrics_keys_str,
            )
            matching_column_names = execute_snowflake_query(rendered_schema_comparison_query, return_type="array")

            # Set up processed_matching_column_names with the appropriate aggregation types
            if metrics_keys_str == "'all_numeric_columns'":
                all_numeric_aggregation = metrics.get("all_numeric_columns", "sum")  # Default to "sum" if not specified
                processed_matching_column_names = [(key, all_numeric_aggregation) for key in matching_column_names]
            else:
                processed_matching_column_names = [
                    (key, value) for key, value in metrics.items() if key in matching_column_names
                ]

            aggregate_comparison_query = Template(
                """
                with old_table as (
                    select
                        coalesce({{ dimension }}, 'no_dimension_value') as {{ dimension }},
                        {% for field in matching_column_names %}
                            {% if field.1 == 'count_distinct' %}
                                round(count(distinct {{ field.0 }}), 0) as old_{{ field.0 }}
                            {% else %}
                                round({{ field.1 }}({{ field.0 }}), 0) as old_{{ field.0 }}
                            {% endif %}
                            {% if not loop.last %}, {% endif %}
                        {% endfor %}
                    from {{ database }}.{{ schema }}.{{ model }}
                    where
                        {{ date_field }}::date >= date_trunc('month', current_date) - interval '7 months'
                        and {{ date_field }}::date < date_trunc('month', current_date)
                    group by 1
                ),
                new_table as (
                    select
                        coalesce({{ dimension }}, 'no_dimension_value') as {{ dimension }},
                        {% for field in matching_column_names %}
                            {% if field.1 == 'count_distinct' %}
                                round(count(distinct {{ field.0 }}), 0) as new_{{ field.0 }}
                            {% else %}
                                round({{ field.1 }}({{ field.0 }}), 0) as new_{{ field.0 }}
                            {% endif %}
                            {% if not loop.last %}, {% endif %}
                        {% endfor %}
                    from {{ dynamic_db }}.{{ schema }}.{{ model }}
                    where
                        {{ date_field }}::date >= date_trunc('month', current_date) - interval '7 months'
                        and {{ date_field }}::date < date_trunc('month', current_date)
                    group by 1
                ),
                join_and_compare as (
                    select
                        *,
                        {% for field in matching_column_names %}
                            round(coalesce(new_{{ field.0 }}, 0) - coalesce(old_{{ field.0 }}, 0), 0)
                            as {{ field.0 }}_diff
                        {% if not loop.last %}, {% endif %}
                        {% endfor %}
                    from
                        old_table
                        full outer join new_table
                            using({{ dimension }})
                )
                select
                    {{ dimension }},
                    {% for field in matching_column_names %}
                        {{ field.0 }}_diff
                    {% if not loop.last %}, {% endif %}
                    {% endfor %}
                from join_and_compare
                where
                    (
                        {% for field in matching_column_names %}
                            abs({{ field.0 }}_diff) >= 0
                        {% if not loop.last %} or {% endif %}
                        {% endfor %}
                    )
                order by 1 desc
                """
            )
            rendered_aggregate_comparison_query = aggregate_comparison_query.render(
                matching_column_names=processed_matching_column_names,
                dynamic_db=dynamic_db,
                model=model,
                database=database,
                schema=schema,
                dimension=dimension,
                date_field=date_field,
            )
            aggregate_comparison_df = execute_snowflake_query(rendered_aggregate_comparison_query)

            # analyze df output and create alerts/logs
            columns_with_diff = []
            columns_with_no_diff = []

            for column in matching_column_names:
                if thresholds:
                    threshold_value = int(thresholds.get("all_numeric_columns", thresholds.get(column, 1)))
                else:
                    threshold_value = 1
                column_diff = f"{column.upper()}_DIFF"
                if column_diff in aggregate_comparison_df.columns:
                    filtered_results = aggregate_comparison_df[
                        aggregate_comparison_df[column_diff].abs() >= threshold_value
                        ]
                    (columns_with_diff if not filtered_results.empty else columns_with_no_diff).append(column)

            # if no columns have differences, use the total count of matching columns
            count_matched = len(columns_with_no_diff) if columns_with_diff else len(matching_column_names)
            count_with_diff = len(columns_with_diff)

            base_message = (
                f"\n\nModels being compared:\n"
                f" - Original: {database}.{schema}.{model}\n"
                f" - Modified: {dynamic_db}.{schema}.{model}\n\n"
                f"Total columns that match: {count_matched}\n"
                f"Total columns with differences: {count_with_diff}\n"
            )

            log_message = base_message

            for column in columns_with_diff:
                if thresholds:
                    threshold_value = int(thresholds.get("all_numeric_columns", thresholds.get(column, 1)))
                else:
                    threshold_value = 1
                column_diff = f"{column.upper()}_DIFF"
                aggregation = metrics.get("all_numeric_columns", metrics.get(column, 1))
                column_header = f"{aggregation}({column})"
                filtered_results = aggregate_comparison_df[
                    aggregate_comparison_df[column_diff].abs() >= threshold_value
                    ]
                if not filtered_results.empty:
                    result_header = f"Results for {column} [threshold: {threshold_value}]:\n"
                    result_table = (
                        f"| {dimension[:25]:<25} | {column_header[:35]:<35} |\n"
                        "|---------------------------|-------------------------------------|\n"
                    )
                    result_rows = "\n".join(
                        f"| {str(row[dimension.upper()])[:25]:<25} | "
                        f"{str(row[column_diff])[:35]:<35} |"
                        for _, row in filtered_results.iterrows()
                    )
                    log_message += f"\n{result_header}{result_table}{result_rows}\n\n"

            log.info(log_message)

            if columns_with_diff:
                columns_with_diff.sort()
                columns_with_diff_str = "\n    - ".join(columns_with_diff)
                pr_message = (
                    f"{base_message}"
                    f"\nColumns with differences:\n```\n    - {columns_with_diff_str}\n```"
                    "\nSee CI step `dbt_tests >> run core metrics test` for more details."
                )
            else:
                pr_message = base_message

            if pr_message and is_ci:
                comment_on_pr(comment_body=pr_message)


if __name__ == "__main__":
    changed_files_str = os.environ.get("CHANGED_FILES")
    if changed_files_str:
        changed_files = changed_files_str.split()
        changed_sql_files = [path.split('/')[-1].replace('.sql', '') for path in changed_files if path.endswith('.sql')]

        is_ci = os.environ.get("CI", "false").lower() == "true"

        models_w_args_list, models_impact_analysis_arguments = parse_ci_impact_analysis_config()

        filtered_sql_files = [model for model in models_w_args_list]
        if filtered_sql_files:
            run_impact_analysis(
                changed_models=filtered_sql_files,
                model_arguments=models_impact_analysis_arguments,
                is_ci=is_ci
            )
        else:
            log.info(
                "No modified models qualify for Custom CI Testing.")
    else:
        log.info(
            "No changed files provided. Please set CHANGED_FILES env var or pass as command-line argument.")
