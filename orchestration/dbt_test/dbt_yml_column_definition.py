import json
from orchestration.utils.snowflake_utils import execute_query
import logging
import sys

logging.basicConfig(
    level=logging.WARNING, format="%(asctime)s %(name)s %(levelname)s: %(message)s"
)
log = logging.getLogger(__name__)


def retrieve_model_manifest_infos_from_sql_file(model_file: str, manifest_full_path: str) \
        -> tuple[str, dict] | tuple[None, None]:
    with open(manifest_full_path, 'r') as f:
        manifest = json.load(f)
    nodes = manifest.get('nodes')
    for node_name, node_values in nodes.items():
        if node_values.get('original_file_path').lower() == model_file:
            return (node_values.get('name').lower(),
                    {'model_file_path': node_values.get('original_file_path').lower(),
                     'snowflake_relation_name': node_values.get('relation_name').lower(),
                     'yml_columns': set(node_values.get('columns').keys()),
                     'snfl_columns': set()})
    return None, None


def get_snowflake_objects_to_query(models_infos: dict) -> dict:
    snfl_objs = dict()
    for db in {model_infos.get('snowflake_relation_name').split('.')[0] for model_infos in
               models_infos.values()}:
        snfl_objs[db] = set()
        for model_name, model_infos in models_infos.items():
            if model_infos.get('snowflake_relation_name').split('.')[0] == db:
                snfl_objs[db].add((model_infos.get('snowflake_relation_name').split('.')[1],
                                   model_infos.get('snowflake_relation_name').split('.')[2]))
    return snfl_objs


def get_snowflake_columns(snfl_objs: dict) -> set[tuple[str, str, str, str]]:
    base_query = """
select
    lower(table_catalog) as table_catalog,
    lower(table_schema) as table_schema,
    lower(table_name) as table_name,
    lower(column_name) as column_name
from {database}.information_schema.columns
where {conditions} false
"""
    final_query = ''
    for db, tables in snfl_objs.items():
        conditions = ''
        for table in tables:
            conditions += (f"(lower(table_schema) = '{table[0].lower()}' "
                           f"and lower(table_name) = '{table[1].lower()}') \n    or ")
        db_query = base_query.format(database=db, conditions=conditions)
        final_query = f"{final_query}{db_query} \n union all \n"
    final_query = final_query.strip().strip('union all').strip()

    query_results = execute_query(query=final_query, returns_results=True)
    return {(row.get('TABLE_CATALOG'), row.get('TABLE_SCHEMA'), row.get('TABLE_NAME'), row.get('COLUMN_NAME')) for row
            in query_results}


def add_snfl_columns_to_models_info(models_infos: dict):
    snfl_objs = get_snowflake_objects_to_query(models_infos)
    snfl_columns = get_snowflake_columns(snfl_objs)
    for model in models_infos:
        snfl_relation = models_infos[model]['snowflake_relation_name'].split('.')
        for column_info in snfl_columns:
            if (column_info[0] == snfl_relation[0] and
                    column_info[1] == snfl_relation[1] and
                    column_info[2] == snfl_relation[2]):
                models_infos[model]['snfl_columns'].add(column_info[3])
    return models_infos


def build_errors_dict(models_infos: dict) -> dict:
    errors = {}
    for model, model_infos in models_infos.items():
        yml_columns = model_infos.get('yml_columns')
        snfl_columns = model_infos.get('snfl_columns')
        missing_sql_columns = yml_columns.difference(snfl_columns)
        missing_yml_columns = snfl_columns.difference(yml_columns)
        if missing_sql_columns or missing_yml_columns:
            errors[model] = {'missing_sql_columns': missing_sql_columns if missing_sql_columns else None,
                             'missing_yml_columns': missing_yml_columns if missing_yml_columns else None}
    return errors


def check_dbt_yml_column_definition(changed_files: list[str]):
    manifest_json = 'dbt/target/manifest.json'
    models_infos = dict()
    for sql_file in changed_files:
        model_name, model_infos = retrieve_model_manifest_infos_from_sql_file(model_file=sql_file,
                                                                              manifest_full_path=manifest_json)
        if model_name and model_infos:
            models_infos[model_name] = model_infos
        else:
            log.error(f"Could not find this model in manifest: {sql_file} "
                      f"Make sure to build the model before running the command.")
            sys.exit(1)
    if models_infos:
        models_infos = add_snfl_columns_to_models_info(models_infos)
    else:
        sys.exit(1)

    errors = build_errors_dict(models_infos)
    if errors:
        output_message = ("\n\nThe following models do not have matching columns between yml and sql files:\n```\n")
        for model, columns in errors.items():
            output_message += f"- {model}: \n"
            output_message += f"    - missing columns in yml file: {columns.get('missing_yml_columns')} \n"
            output_message += f"    - missing columns in sql file: {columns.get('missing_sql_columns')} \n"
        output_message += ("``` \n"
                           "⚠ Make sure to build the models before running the `run_dbt_check` command.")
        log.error(output_message)
        sys.exit(1)


if __name__ == '__main__':
    # changed_files_str = os.environ.get("CHANGED_FILES")
    changed_files_str = "dbt/models/transformation/_deprecated/adhoc/rev_eor_split.sql"

    if changed_files_str is None and len(sys.argv) > 1:
        changed_files_str = sys.argv[1]

    if changed_files_str:
        changed_files = changed_files_str.split()
        sql_changed_files = [changed_file.replace('dbt/', '') for changed_file in changed_files if
                             changed_file.endswith('.sql')
                             and changed_file.startswith('dbt/models/')
                             and ('/_deprecated/' not in changed_file)
                             ]
        if sql_changed_files:
            check_dbt_yml_column_definition(changed_files=sql_changed_files)
    else:
        log.error(
            "No changed files provided. Please set CHANGED_FILES env var or pass as command-line argument.")
        sys.exit(1)
