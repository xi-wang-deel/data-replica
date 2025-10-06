from sqlglot.optimizer.qualify import qualify
from sqlglot import exp, parse
from compiled_sql_parser import get_changed_sql_files, find_compiled_sql_files
import os
import logging
import pprint

# Set up logging
logging.basicConfig(level=logging.INFO, format='%(asctime)s - %(levelname)s - %(message)s')
logger = logging.getLogger(__name__)


def extract_table_references(ast):
    table_refs = set()
    cte_names = set()

    def traverse(node):
        if isinstance(node, exp.With):
            for cte in node.expressions:
                cte_names.add(cte.alias)
                traverse(cte.this)
        elif isinstance(node, exp.From):
            if isinstance(node.this, exp.Table):
                add_table_reference(node.this)
        elif isinstance(node, exp.Join):
            if isinstance(node.this, exp.Table):
                add_table_reference(node.this)
        elif isinstance(node, exp.Table):
            add_table_reference(node)

        # Traverse child nodes
        if hasattr(node, 'args'):
            for arg in node.args.values():
                if isinstance(arg, (list, tuple)):
                    for item in arg:
                        traverse(item)
                else:
                    traverse(arg)

    def add_table_reference(table_node):
        table_name = table_node.name
        if table_node.db:
            table_name = f"{table_node.db}.{table_name}"
        if table_node.catalog:
            table_name = f"{table_node.catalog}.{table_name}"
        table_refs.add(table_name)

    traverse(ast)

    # Remove CTE names from table_refs
    actual_table_refs = table_refs - cte_names
    return sorted(actual_table_refs)


def process_sql_file(sql_file_path):
    """
    Process a single SQL file and return the list of table references.

    Args:
        sql_file_path (str): Path to the SQL file.

    Returns:
        list: List of table references.
    """
    try:
        with open(sql_file_path, 'r') as file:
            sql = file.read()

        # Execute code
        ast = parse(sql)[0]  # returns first AST
        q_ast = qualify(ast)  # Qualify the single AST
        table_references = extract_table_references(q_ast)

        return table_references

    except Exception as e:
        logger.error(f"Error processing SQL file {sql_file_path}: {e}")
        return {}


def main():
    # Get changed SQL files
    changed_files = get_changed_sql_files()

    # Find compiled SQL files
    compiled_files = find_compiled_sql_files()

    files_to_process = []
    for changed_file in changed_files:
        for compiled_file, compiled_path in compiled_files.items():
            if os.path.basename(changed_file) in compiled_file:
                files_to_process.append(compiled_path)
                break  # Stop searching once we find a match

    # Process each file
    results = {}
    for sql_file in files_to_process:
        logger.info(f"Processing file: {sql_file}")
        table_references = process_sql_file(sql_file)

        filename = os.path.basename(sql_file)
        results[filename] = table_references

        logger.info(f"Output generated for {filename}")

    # Print all results
    print("\nAll processed files and their table references:")
    pprint.pprint(results)


if __name__ == "__main__":
    main()
