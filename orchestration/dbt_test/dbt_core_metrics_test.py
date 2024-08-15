import os
import pandas as pd
from jinja2 import Template
from orchestration.utils.logging_utils import log
from orchestration.utils.github_utils import comment_on_pr
from orchestration.utils.snowflake_utils import execute_query


def execute_snowflake_query(query, return_type="dataframe"):
    """
    Executes a Snowflake SQL query and returns the results in the specified format.

    Arguments:
    query (str): The SQL query to be executed against the Snowflake database.
    return_type (str, optional): Specifies the format in which the results should be returned.
                                 Defaults to "dataframe".
                                 - "dataframe": Returns a pandas DataFrame containing the query results.
                                 - "array": Returns the query results as a flattened list.
    """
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


def test_core_metrics():
    """
    Tests core metrics by comparing data between the original and modified versions of the
    'fact_organization_product_monthly' table in Snowflake. The function dynamically retrieves
    the current pull request number, generates and executes queries to identify matching columns,
    and then compares the data across these columns.

    Steps:
    1. Retrieve the GitHub Pull Request number from the environment variable `GITHUB_PULL_REQUEST`.
    2. Generate a SQL query to compare the schema of the original and modified versions of
       'fact_organization_product_monthly', identifying matching columns with specific data types.
    3. Render the schema comparison query and execute it to obtain the matching column names.
    4. Generate a SQL query to compare aggregated data between the original and modified tables
       across the matching columns over the last 6 months. This section utilizes the matching column
       from the previous query to loop through all columns.
    5. Execute the comparison query and identify columns with significant differences in their data.
    6. Log the results of the comparison, including the number of matching columns and the value details
       of any columns with significant differences.
    7. Prepare a message summarizing the comparison results and post it as a comment on the pull request.

    Raises:
    ValueError: If the `GITHUB_PULL_REQUEST` environment variable is not set.
    """
    dynamic_db = "PR" + str(os.getenv('GITHUB_PULL_REQUEST'))  # get PR#
    if not dynamic_db:
        raise ValueError("GITHUB_PULL_REQUEST environment variable is not set.")

    schema_comparison_query = Template(
        """
        with old_table as (
            select
                table_catalog as table_catalog_old,
                table_schema as table_schema_old,
                column_name as column_name_old,
                ordinal_position as ordinal_position_old,
                data_type as data_type_old
            from analytics.information_schema.columns
            where table_name ilike 'fact_organization_product_monthly'
        ),
        new_table as (
            select
                table_catalog as table_catalog_new,
                table_schema as table_schema_new,
                column_name as column_name_new,
                ordinal_position as ordinal_position_new,
                data_type as data_type_new,
                concat(table_catalog_new, '.', table_schema_new, '.', column_name_new) as table_name_new
            from {{ dynamic_db }}_analytics.information_schema.columns
            where table_name ilike 'fact_organization_product_monthly'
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
            lower(data_type_new) in ('number', 'float')
            and status = 'match_and_tested';
        """
    )
    rendered_schema_comparison_query = schema_comparison_query.render(
        dynamic_db=dynamic_db
    )
    matching_column_names = execute_snowflake_query(rendered_schema_comparison_query, return_type="array")

    sql_query = Template(
        """
        with old_table as (
            select
                date_trunc(month, reporting_month) as month,
                {% for field in matching_column_names %}
                    round(sum({{ field }}), 0) as old_{{ field }}
                    {% if not loop.last %}, {% endif %}
                {% endfor %}
            from analytics.dbt_core.fact_organization_product_monthly
            where
                reporting_month >= date_trunc('month', current_date) - interval '6 months'
            group by 1
        ),
        new_table as (
            select
                date_trunc(month, reporting_month) as month,
                {% for field in matching_column_names %}
                    round(sum({{ field }}), 0) as new_{{ field }}
                    {% if not loop.last %}, {% endif %}
                {% endfor %}
            from {{ dynamic_db }}_analytics.dbt_core.fact_organization_product_monthly
            where
                reporting_month >= date_trunc('month', current_date) - interval '6 months'
            group by 1
        ),
        join_and_compare as (
            select
                *,
                {% for field in matching_column_names %}
                    round(coalesce(new_{{ field }}, 0) - coalesce(old_{{ field }}, 0), 0) as {{ field }}_diff
                {% if not loop.last %}, {% endif %}
                {% endfor %}
            from
                old_table
                full outer join new_table
                    using(month)
        )
        select
            month,
            {% for field in matching_column_names %}
                {{ field }}_diff
            {% if not loop.last %}, {% endif %}
            {% endfor %}
        from join_and_compare
        where
            (
                {% for field in matching_column_names %}
                    abs({{ field }}_diff) >= 10
                {% if not loop.last %} or {% endif %}
                {% endfor %}
            )
        order by 1 desc
        """
    )
    rendered_sql_query = sql_query.render(
        matching_column_names=matching_column_names,
        dynamic_db=dynamic_db,
    )
    result_df = execute_snowflake_query(rendered_sql_query)

    columns_with_diff = []
    columns_with_no_diff = []

    for column in matching_column_names:
        column_diff = f"{column.upper()}_DIFF"
        if column_diff in result_df.columns:
            filtered_results = result_df[result_df[column_diff].abs() > 1]
            # append columns with all differences over a value of 1
            (columns_with_diff if not filtered_results.empty else columns_with_no_diff).append(column)

    if columns_with_diff:
        count_matched = len(columns_with_no_diff)
    else:
        # query output will be none, use count of match columns
        count_matched = len(matching_column_names)
    count_with_diff = len(columns_with_diff)

    # log summary stats
    log_message = (
        f"\n"
        f"Models being compared:\n"
        f" - Original: ANALYTICS.DBT_CORE.FACT_ORGANIZATION_PRODUCT_MONTHLY\n"
        f" - Modified: {dynamic_db}_ANALYTICS.DBT_CORE.FACT_ORGANIZATION_PRODUCT_MONTHLY\n"
        f"\n"
        f"Total columns that match: {count_matched}\n"
        f"Total columns with differences: {count_with_diff}\n"
    )

    # log aggregate differences for all columns with differences
    for column in columns_with_diff:
        column_diff = f"{column.upper()}_DIFF"
        filtered_results = result_df[result_df[column_diff].abs() > 1]
        if not filtered_results.empty:
            result_header = f"Results for {column_diff}:\n"
            result_table = (
                "| Month           | {:<15} |\n"
                "|-----------------|-----------------|\n"
            ).format(column_diff)

            result_rows = "\n".join(
                f"| {row['MONTH'].strftime('%Y-%m-%d') if pd.notna(row['MONTH']) else 'N/A':<15} | "
                f"{row[column_diff]:<15} |"
                for _, row in filtered_results.iterrows()
            )

            log_message += f"\n{result_header}{result_table}{result_rows}\n\n"

    log.info(log_message)

    # prepare PR message
    pr_message = ""

    if columns_with_diff:
        columns_with_diff.sort()
        columns_with_diff_str = "\n    - ".join(columns_with_diff)
        pr_message = (
            f"\n\nTotal columns that match: {count_matched}"
            f"\nTotal columns with differences: {count_with_diff}"
            "\n\nColumns with differences:"
            f"\n```\n    - {columns_with_diff_str}\n```"
            "\nSee CI step `dbt_tests >> run core metrics test` for more details."
        )
    elif count_matched > 0:
        pr_message = (
            f"\n\nTotal columns that match: {count_matched}"
            f"\nTotal columns with differences: {count_with_diff}"
        )

    if pr_message:
        comment_on_pr(comment_body=pr_message)


if __name__ == "__main__":
    changed_files_str = os.environ.get("CHANGED_FILES")
    if changed_files_str:
        changed_files = changed_files_str.split()

        # check if 'fact_organization_product_monthly.sql' is in the list of changed files
        if any('fact_organization_product_monthly.sql' in file for file in changed_files):
            test_core_metrics()
        else:
            log.info(
                "No changes to fact_organization_product_monthly, skipping core metrics test.")
    else:
        log.info(
            "No changed files provided. Please set CHANGED_FILES env var or pass as command-line argument.")
