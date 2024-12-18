import os
import yaml
from jinja2 import Template
from orchestration.utils.logging_utils import log
from orchestration.utils.snowflake_utils import execute_query


def load_config(file_path):
    """
    Loads a YAML configuration file from the specified path and returns its contents as a dictionary.

    Arguments:
    - `file_path` (str): The filepath for the configuration settings for this script.
    """
    with open(file_path, 'r') as file:
        return yaml.safe_load(file)


def fetch_column_info(sources):
    """
    Retrieves column metadata for a specified table from Snowflake's `INFORMATION_SCHEMA`.
    We utilize the function input to declare DB, schema, and table name for the source.

    Arguments:
    - `sources` (array): An array value pulled from the configuration file, containing table references
    """
    column_data = {}

    for table_path in sources:
        try:
            # Split table path into database, schema, and table names
            database, schema, table = table_path.split(".")
            log.info(f"Fetching columns for {table_path}...")

            # Query to fetch column metadata
            metadata_query = f"""
                SELECT COLUMN_NAME, DATA_TYPE, IS_NULLABLE, CHARACTER_MAXIMUM_LENGTH, NUMERIC_PRECISION
                FROM {database}.INFORMATION_SCHEMA.COLUMNS
                WHERE TABLE_SCHEMA = '{schema.upper()}'
                AND TABLE_NAME = '{table.upper()}';
            """
            metadata_result = execute_query(query=metadata_query, returns_results=True)

            # Query to fetch column descriptions
            description_query = f"""
                SELECT column_name, coalesce(source_comment, 'TBD') as source_comment
                FROM analytics.data_internal.database_model_details
                WHERE true
                  AND lower(table_db_source) = 'deel_public'
                  AND lower(table_schema_snowflake) = '{schema.lower()}'
                  AND lower(table_name_snowflake) = '{table.lower()}';
            """
            description_result = execute_query(query=description_query, returns_results=True)

            # Map column descriptions to column names
            column_descriptions = {
                row["COLUMN_NAME"]: row.get("SOURCE_COMMENT", None)
                for row in description_result
            }

            column_data[table_path] = [
                {
                    "COLUMN_NAME": row["COLUMN_NAME"],
                    "DATA_TYPE": row["DATA_TYPE"],
                    "IS_NULLABLE": row["IS_NULLABLE"],
                    "CHARACTER_MAXIMUM_LENGTH": row["CHARACTER_MAXIMUM_LENGTH"],
                    "NUMERIC_PRECISION": row["NUMERIC_PRECISION"],
                    "SOURCE_COMMENT": column_descriptions.get(row["COLUMN_NAME"], None),
                }
                for row in metadata_result
            ]
            log.info(f"Successfully fetched {len(column_data[table_path])} columns for {table_path}.")

        except Exception as e:
            log.error(f"Error fetching columns for {table_path}: {e}")

    return column_data


def categorize_column(column):
    """
    Categorizes a column based on its name and data type, providing logical groupings for downstream tasks.

    Arguments:
    - `column` (str): The name of the column to be classified/categorized.
    """
    column_type = column["DATA_TYPE"].lower()

    if "id" in column["COLUMN_NAME"].lower():
        return "IDs"
    elif column_type in ["varchar", "char", "text"]:
        return "Strings"
    elif column_type in ["int", "bigint", "decimal", "float", "number"]:
        return "Numerics"
    elif column_type in ["boolean"]:
        return "Booleans"
    elif column_type in ["date"]:
        return "Dates"
    elif column_type in ["timestamp", "datetime", "timestamp_tz", "timestamp_ntz"]:
        return "Timestamps"
    elif column_type in ["json", "variant", "array"]:
        return "Semi-structured data"
    else:
        return "Other"


def order_columns(columns):
    """
    Groups and orders columns in a structured format for model generation or documentation purposes.

    Arguments:
    - `columns` (list of dicts): A list where each dictionary contains details about a column:
        - `name`: The column name.
        - `type`: The column data type.
    """
    category_order = [
        "Primary Key", "IDs", "Strings", "Numerics", "Booleans", "Dates", "Timestamps",
        "Semi-structured data", "Other"
    ]

    categorized_columns = {category: [] for category in category_order}

    for column in columns:
        category = categorize_column(column)
        categorized_columns.get(category, categorized_columns["Other"]).append(column)

    # Create a list of categories with columns present
    categories_with_columns = [category for category, cols in categorized_columns.items() if cols]

    # Order the columns based on the predefined category order
    ordered_columns = [col for category in category_order for col in categorized_columns[category]]

    return ordered_columns, categorized_columns, categories_with_columns


def generate_sources_file(table_path, sources_list, target_schema, template_path, output_dir):
    """
    Generates a `sources.yml` file based on the provided sources, template, and target schema.
    If a file already exists, we will regenerate a new file combining the existing and new sources.

    Arguments:
    - `table_path` (str): The fully qualified table path in the format `database.schema.table`.
    - `sources_list` (list of str): List of source table names to be included in the file.
    - `target_schema` (str): The schema name where the sources are targeted.
    - `template_path` (str): The path to the template file used for rendering the sources file.
    - `output_dir` (str): The directory where the generated `sources.yml` file will be saved.
    """
    database, schema, table = table_path.split(".")

    with open(template_path, "r") as template_file:
        template_content = template_file.read()

    template = Template(template_content)
    context_data = {
        "database": database,
        "schema_name": schema,
        "sources_list": sources_list
    }

    os.makedirs(output_dir, exist_ok=True)
    output_file = os.path.join(output_dir, f"_{target_schema}_sources.yml")

    existing_sources = []
    if os.path.exists(output_file):
        with open(output_file, "r") as file:
            existing_content = yaml.load(file, Loader=yaml.FullLoader)
            existing_sources = existing_content.get('sources')

    existing_source_names = [table["name"] for sources in existing_sources for table in sources["tables"]]
    all_source_names = existing_source_names + [table for table in sources_list if table not in existing_source_names]

    context_data['sources_list'] = all_source_names

    rendered_content = template.render(context_data)

    with open(output_file, "w") as file:
        file.write(rendered_content)
        if not rendered_content.endswith('\n'):
            file.write('\n')
    log.info(f"\033[32m[SUCCESS]\033[0m Generated {output_file}")


def generate_file_from_template(
        file_type,
        table_path,
        column_info_list,
        dbt_group,
        target_schema,
        model_tag,
        filter_fivetran_deleted,
        template_path,
        output_dir):
    """
    Generates a file (YAML, SQL, or Markdown) based on a provided template, table metadata, and context.

    Arguments:
    - `file_type` (str): The type of file to generate (`model_descriptions`, `field_descriptions`, or other types).
    - `table_path` (str): The fully qualified table path in the format `database.schema.table`.
    - `column_info_list` (list of dicts): A list of dictionaries containing column metadata (name, type, etc.).
    - `dbt_group` (str): The dbt group associated with the generated file.
    - `target_schema` (str): The schema name where the generated model is targeted.
    - `model_tag` (str): A tag to associate with the generated model for tracking or organization purposes.
    - `filter_fivetran_deleted` (bool): A flag indicating whether to filter out rows marked as deleted by Fivetran.
    - `template_path` (str): The path to the template file used for rendering the output.
    - `output_dir` (str): The directory where the generated file will be saved.
    """
    database, schema, table = table_path.split(".")
    model_name = f"stg_{target_schema.lower()}__{table.lower()}"

    ordered_columns, categorized_columns, categories_with_columns = order_columns(column_info_list)

    with open(template_path, "r") as template_file:
        template_content = template_file.read()

    # Prepare the data to be rendered into the template
    template = Template(template_content)
    context_data = {
        "database": database,
        "table_name": table,
        "model_name": model_name,
        "schema_name": schema,
        "dbt_group": dbt_group,
        "target_schema": target_schema,
        "model_tag": model_tag,
        "filter_fivetran_deleted": filter_fivetran_deleted,
        "columns": [
            {
                "column_name": column["COLUMN_NAME"].lower(),
                "doc_block_reference": f'{{{{ doc("{model_name}__{column["COLUMN_NAME"].lower()}") }}}}',
                "source_comment": column["SOURCE_COMMENT"] if column["SOURCE_COMMENT"] is not None else "TBD",
            }
            for column in ordered_columns
        ],
        "categorized_columns": categorized_columns,
        "categories_with_columns": categories_with_columns,
    }

    rendered_content = template.render(context_data)

    os.makedirs(output_dir, exist_ok=True)

    # Determine the appropriate file name based on the file_type
    if file_type == "model_descriptions":
        output_file = os.path.join(output_dir, f"{model_name}.yml")
    elif file_type == "field_descriptions":
        output_file = os.path.join(output_dir, f"{model_name}.md")
    else:
        output_file = os.path.join(output_dir, f"{model_name}.sql")

    if os.path.exists(output_file):
        log.info(
            f"\033[33m[WARNING]\033[0m {output_file} already exists. Skipping creation.")
    else:
        with open(output_file, "w") as file:
            file.write(rendered_content)
            if not rendered_content.endswith('\n'):
                file.write('\n')

        log.info(f"\033[32m[SUCCESS]\033[0m Generated {output_file}")


def main():
    """
    The main orchestration function for generating staging files.

    Arguments:
    None. The function retrieves its configuration and input data from predefined paths and files.
    """
    config = load_config('orchestration/generate_stg_files_pkg/generate_stg_files/generate_stg_files_config.yml')

    dbt_group = config['dbt_group']
    target_schema = config['target_schema']
    model_tag = config['model_tag']
    filter_fivetran_deleted = config['filter_fivetran_deleted']
    sources = config['sources']
    sources_list = [source.split('.')[-1] for source in list(sources)]

    log.info("Starting column information fetch...")
    column_info = fetch_column_info(sources)

    # Templates and output directories for different file types
    templates = {
        "model_descriptions": "orchestration/generate_stg_files_pkg/templates/template_stg_yml.yml",
        "models": "orchestration/generate_stg_files_pkg/templates/template_stg_sql.sql",
        "field_descriptions": "orchestration/generate_stg_files_pkg/templates/template_stg_md.md",
        "sources": "orchestration/generate_stg_files_pkg/templates/template_sources.yml"
    }

    # Output directories for different file types
    output_dirs = {
        "model_descriptions": "dbt/models/transformation/staging/{target_schema}/_model_descriptions",
        "models": "dbt/models/transformation/staging/{target_schema}",
        "field_descriptions": "dbt/models/transformation/staging/{target_schema}/_field_descriptions/",
        "sources": "dbt/models/transformation/staging/{target_schema}"
    }

    # Process each table for file types other than "sources"
    for table, columns in column_info.items():
        schema = target_schema
        for file_type, template_path in templates.items():
            if file_type != "sources":  # Only process non-sources files inside the loop
                output_dir = output_dirs[file_type].format(target_schema=schema)
                generate_file_from_template(
                    file_type,
                    table,
                    columns,
                    dbt_group,
                    target_schema,
                    model_tag,
                    filter_fivetran_deleted,
                    template_path,
                    output_dir
                )

    # Process only the first table in the loop
    for idx, (table, columns) in enumerate(column_info.items()):
        if idx == 0:
            output_dir = output_dirs["sources"].format(target_schema=target_schema)
            generate_sources_file(
                table,
                sources_list,
                target_schema,
                templates["sources"],
                output_dir
            )

    log.info("Column information received, Model YAML, SQL, and MD files generated. Sources YML generated.")


if __name__ == "__main__":
    main()
