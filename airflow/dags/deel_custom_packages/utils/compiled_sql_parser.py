from sqlglot.optimizer.scope import find_all_in_scope
from sqlglot.optimizer.qualify import qualify
from sqlglot import exp, parse
from sqlglot.lineage import lineage
from dbt_manifest_utils import load_dbt_manifest
import logging
import subprocess
import os
import pprint

# Set up logging
logging.basicConfig(level=logging.INFO, format='%(asctime)s - %(levelname)s - %(message)s')
logger = logging.getLogger(__name__)


def trim_path(path):
    dbt_index = path.find('dbt/')
    return path[dbt_index:] if dbt_index != -1 else path


def get_changed_sql_files():
    """
    Get a list of changed SQL files, including uncommitted changes.

    Returns:
        list: A list of changed SQL file paths.
    """
    try:
        # Get changed files from git diff
        diff_command = ["git", "diff", "--name-only", "master"]
        diff_output = subprocess.check_output(diff_command, universal_newlines=True).splitlines()

        # Get untracked files
        untracked_command = ["git", "ls-files", "--others", "--exclude-standard"]
        untracked_output = subprocess.check_output(untracked_command, universal_newlines=True).splitlines()

        # Combine and filter for .sql files
        all_changed_files = diff_output + untracked_output
        sql_files = [(trim_path(file)) for file in all_changed_files if file.endswith('.sql')]

        return sql_files
    except subprocess.CalledProcessError as e:
        logger.error(f"Error executing git command: {e}")
        return []
    except Exception as e:
        logger.error(f"Unexpected error in get_changed_sql_files: {e}")
        return []


def find_compiled_sql_files(target_dir='dbt/target/compiled/snowflake/models'):
    """
    Find all .sql files nested in subdirectories at the specified local path.

    Args:
        target_dir (str): The target directory to search for .sql files.
                          Defaults to 'dbt/target/compiled/snowflake/models'.

    Returns:
        list: A list of file paths for all .sql files found.
    """
    root_path = os.getcwd()
    local_target_path = os.path.join(root_path, target_dir)
    compiled_files = {}
    try:
        for root, dirs, files in os.walk(local_target_path):
            for file in files:
                if file.endswith('.sql'):
                    full_path = os.path.join(root, file)
                    trimmed_path = trim_path(full_path)
                    compiled_files[file] = trimmed_path
        return compiled_files
    except Exception as e:
        logger.error(f"Error finding compiled SQL files: {e}")
        return {}


def find_columns(node):
    """
        This function extracts all columns from CTE's in the qualified AST.
    """

    if isinstance(node, exp.CTE):
        yield node
    for child in node.args.values():
        if isinstance(child, list):
            for item in child:
                yield from find_columns(item)
        elif isinstance(child, exp.Expression):
            yield from find_columns(child)


def process_final_cte(sql):
    ast = parse(sql)[0]  # returns first AST
    q_ast = qualify(ast)  # Qualify the single AST
    all_columns = list(find_all_in_scope(q_ast, exp.Column))
    final_columns = [col for col in all_columns if col.table == 'final']

    result = {}

    for col in final_columns:
        column_name = col.name

        try:
            # Trace the lineage of each column
            node = lineage(col, q_ast)

            # Find the original source
            source = None
            for n in reversed(list(node.walk())):
                if isinstance(n.expression, (exp.Table, exp.Column)):
                    if isinstance(n.expression, exp.Table):
                        source = f"{n.expression.catalog}.{n.expression.db}.{n.expression.name}.{column_name}"
                    else:  # Column
                        source = f"{n.expression.table}.{n.expression.name}"
                    break

            if not source:
                source = node.expression.sql()

            result[column_name] = {
                'column_name': column_name,
                'column_description': '',  # Placeholder, as we don't have this information from the AST
                'full_column_reference': source,
                # Change from hardcoded ref
                'has_doc_block': False,  # Placeholder, as we don't have this information from the AST
                'has_test': False,  # Placeholder, as we don't have this information from the AST
                'tests': [],  # Placeholder, as we don't have this information from the AST
                'source': source
            }
        except Exception as e:
            print(f"Error processing column {column_name}: {str(e)}")
            result[column_name] = {
                'column_name': column_name,
                'column_description': '',
                'full_column_reference': source,
                'has_doc_block': False,
                'has_test': False,
                'tests': [],
                'source': column_name
            }

    return result


def process_manifest(manifest, model_var):
    # Process model data
    table_data = {}
    for node in manifest["nodes"].values():
        if node['resource_type'] == 'model' and model_var in node['unique_id']:
            for column_name, column in node['columns'].items():
                table_data[column_name] = {
                    "column_name": column_name,
                    "has_test": False,
                    "tests": [],
                    "has_doc_block": bool(column['description']),
                    "column_description": column['description'],
                    "full_column_reference": f"{node['relation_name'].lower()}.{column_name}",
                    "source": "",
                }

    # Process test data
    for node in manifest["nodes"].values():
        if node['resource_type'] == 'test' and node['package_name'] != 'dbt_project_evaluator':
            file_key_name = node.get('file_key_name')
            if file_key_name and model_var in file_key_name:
                column_name = node['test_metadata']['kwargs']['column_name']
                if column_name in table_data:
                    if 'tests' not in table_data[column_name]:
                        table_data[column_name]['tests'] = []

                    test_info = {
                        'test_node_name': node['name'],
                        'test_type': node['test_metadata']['name']
                    }

                    table_data[column_name]['tests'].append(test_info)
                    table_data[column_name]['has_test'] = True

    # Format the output
    result = {'table': table_data}
    return result


def combine_column_metadata(sql, manifest, model_var):
    # Get data from process_final_cte
    cte_data = process_final_cte(sql)

    # Get data from process_manifest
    manifest_data = process_manifest(manifest, model_var)['table']

    # Combine the data
    combined_data = {}

    for column_name, cte_info in cte_data.items():
        combined_data[column_name] = cte_info.copy()  # Start with CTE data

        # If the column exists in manifest data, update with that information
        if column_name in manifest_data:
            manifest_info = manifest_data[column_name]

            # Update fields from manifest data
            combined_data[column_name].update({
                'column_description': manifest_info['column_description'],
                'full_column_reference': manifest_info['full_column_reference'],
                'has_doc_block': manifest_info['has_doc_block'],
                'has_test': manifest_info['has_test'],
                'tests': manifest_info['tests'],
            })

        # If 'source' is empty in CTE data, use the one from manifest data
        if not combined_data[column_name]['source'] and 'source' in manifest_info:
            combined_data[column_name]['source'] = manifest_info['source']

    return combined_data


def process_sql_file(sql_file_path, manifest):
    """
    Process a single SQL file and return the combined column metadata.

    Args:
        sql_file_path (str): Path to the SQL file.
        manifest (dict): The loaded DBT manifest.

    Returns:
        dict: Combined column metadata for the SQL file.
    """
    try:
        with open(sql_file_path, 'r') as file:
            sql = file.read()

        model_var = os.path.basename(sql_file_path).replace('.sql', '')

        result = combine_column_metadata(sql, manifest, model_var)

        return result

    except Exception as e:
        logger.error(f"Error processing SQL file {sql_file_path}: {e}")
        return {}


def main():
    # Get changed SQL files
    changed_files = get_changed_sql_files()

    # Find compiled SQL files
    compiled_files = find_compiled_sql_files()
    # print(compiled_files)

    files_to_process = []
    for changed_file in changed_files:
        for compiled_file, compiled_path in compiled_files.items():
            if os.path.basename(changed_file) in compiled_file:
                files_to_process.append(compiled_path)
                break  # Stop searching once we find a match

    # Load manifest
    root_path = os.getcwd()
    manifest_base = 'dbt/target/manifest.json'
    manifest_path = os.path.join(root_path, manifest_base)
    manifest = load_dbt_manifest(manifest_path)

    # Process each file
    for sql_file in files_to_process:
        logger.info(f"Processing file: {sql_file}")
        result = process_sql_file(sql_file, manifest)

        filename = os.path.basename(sql_file)

        # Print output to console
        pprint.pprint(result)
        logger.info(f"Output generated for {filename}")


if __name__ == "__main__":
    main()
