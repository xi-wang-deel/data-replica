import yaml
import json
from datetime import datetime
from typing import Dict, Optional, List, Tuple, Any
from pathlib import Path
from time import perf_counter
import multiprocessing as mp
from concurrent.futures import ProcessPoolExecutor

from data_classification.utils.logger_config import get_logger
from data_classification.models.metadata import ClassifierDiff, TableDiff, YamlDiffResult

# Logger Instance
logger = get_logger(__name__)


def find_document_boundaries(file_path: Path) -> List[Tuple[int, int]]:
    """
    Find start and end positions of each YAML document in the file.
    Returns list of (start_pos, length) tuples.
    """
    boundaries = []
    start_pos = 0
    current_pos = 0

    with open(file_path, 'r') as f:
        content = f.read()

    lines = content.split('\n')
    for i, line in enumerate(lines):
        if line.strip() == '---':
            if i > 0:  # Not the first separator
                length = current_pos - start_pos
                if length > 0:
                    boundaries.append((start_pos, length))
                start_pos = current_pos
        current_pos += len(line) + 1  # +1 for newline

    # Add the last document
    if current_pos > start_pos:
        boundaries.append((start_pos, current_pos - start_pos))

    return boundaries


def process_yaml_chunk(args: Tuple[Path, int, int]) -> Optional[dict]:
    """
    Process a chunk of YAML file and return the parsed document.
    Args are (file_path, start_pos, length)
    """
    file_path, start_pos, length = args
    try:
        with open(file_path, 'r') as f:
            f.seek(start_pos)
            content = f.read(length)
            doc = yaml.safe_load(content)
            if doc and isinstance(doc, dict) and 'table' in doc:
                return doc
    except Exception as e:
        logger.warning(f"Failed to parse YAML chunk at position {start_pos}: {str(e)}")
    return None


def load_yaml_file_parallel(file_path: Path, max_workers: Optional[int] = None) -> Dict[str, dict]:
    """
    Load YAML file using parallel processing.
    Returns dictionary of table_ref -> document mappings.
    """
    start_time = perf_counter()

    # Find document boundaries
    boundaries = find_document_boundaries(file_path)
    logger.info(f"Found {len(boundaries)} documents in {file_path}")

    # Prepare arguments for parallel processing
    process_args = [(file_path, start, length) for start, length in boundaries]

    # Use max_workers if specified, otherwise use CPU count - 1
    if max_workers is None:
        max_workers = max(1, mp.cpu_count() - 1)

    # Process chunks in parallel
    tables = {}
    with ProcessPoolExecutor(max_workers=max_workers) as executor:
        for doc in executor.map(process_yaml_chunk, process_args):
            if doc and 'table' in doc:
                table_ref = doc['table'].get('name', '').lower()
                if table_ref:
                    tables[table_ref] = doc

    logger.info(f"Loaded {len(tables)} tables in {perf_counter() - start_time:.2f} seconds")
    return tables


def compare_tables(table1: dict, table2: dict) -> Optional[TableDiff]:
    """Compare two table documents and identify differences."""
    # Create column maps with classifiers
    cols1 = {
        col['name'].lower(): frozenset(col.get('classifiers', []))
        for col in table1['table'].get('columns', [])
    }
    cols2 = {
        col['name'].lower(): frozenset(col.get('classifiers', []))
        for col in table2['table'].get('columns', [])
    }

    # Find column differences
    col_names1 = set(cols1)
    col_names2 = set(cols2)
    new_columns = col_names1 - col_names2
    removed_columns = col_names2 - col_names1

    # Check for classifier changes in common columns
    modified_columns = {}
    common_columns = col_names1 & col_names2

    for col in common_columns:
        classifiers1 = cols1[col]
        classifiers2 = cols2[col]

        if classifiers1 != classifiers2:
            modified_columns[col] = ClassifierDiff(
                added=set(classifiers1) - set(classifiers2),
                removed=set(classifiers2) - set(classifiers1),
                column_name=col
            )

    if new_columns or removed_columns or modified_columns:
        return TableDiff(
            new_columns=new_columns,
            removed_columns=removed_columns,
            modified_columns=modified_columns,
            table_reference=table1['table']['name'].lower()
        )

    return None


def compare_yaml_files(
        file1: Path,
        file2: Path,
        max_workers: Optional[int] = None
) -> YamlDiffResult:
    """
    Compare two YAML files using parallel processing.

    Args:
        file1: Path to first YAML file (new version)
        file2: Path to second YAML file (old version)
        max_workers: Maximum number of worker processes to use

    Returns:
        YamlDiffResult containing all differences between the files
    """
    start_time = perf_counter()
    logger.info(f"Starting parallel comparison of:\n  1: {file1}\n  2: {file2}")

    try:
        # Load both files in parallel
        logger.info("Loading files in parallel...")
        tables1 = load_yaml_file_parallel(file1, max_workers)
        tables2 = load_yaml_file_parallel(file2, max_workers)

        # Initialize diff result
        diff_result = YamlDiffResult()

        # Find new and removed tables
        table_refs1 = set(tables1)
        table_refs2 = set(tables2)

        diff_result.new_tables = table_refs1 - table_refs2
        diff_result.removed_tables = table_refs2 - table_refs1

        # Compare common tables
        common_tables = table_refs1 & table_refs2
        logger.info(f"Comparing {len(common_tables)} common tables...")

        # Prepare arguments for parallel table comparison
        compare_args = [(tables1[ref], tables2[ref]) for ref in common_tables]

        # Process comparisons in parallel
        with ProcessPoolExecutor(max_workers=max_workers) as executor:
            futures = {
                executor.submit(compare_tables, t1, t2): t1['table']['name'].lower()
                for t1, t2 in compare_args
            }

            for future in futures:
                table_ref = futures[future]
                try:
                    result = future.result()
                    if result:
                        diff_result.modified_tables[table_ref] = result
                except Exception as e:
                    logger.error(f"Error comparing table {table_ref}: {str(e)}")

        total_time = perf_counter() - start_time
        logger.info(f"Comparison completed in {total_time:.2f} seconds")
        logger.info(str(diff_result))

        return diff_result

    except Exception as e:
        logger.error(f"Error comparing YAML files: {str(e)}")
        raise


def format_diff_results(diff_result: YamlDiffResult) -> List[str]:
    """Format the diff results into human-readable strings."""
    if not diff_result.has_changes():
        return ["No changes detected"]

    formatted_results = []

    if diff_result.new_tables:
        formatted_results.extend(f"New Table: {table}" for table in sorted(diff_result.new_tables))

    if diff_result.removed_tables:
        formatted_results.extend(f"Removed Table: {table}" for table in sorted(diff_result.removed_tables))

    for table_ref, table_diff in sorted(diff_result.modified_tables.items()):
        formatted_results.append(f"\nModified Table: {table_ref}")

        if table_diff.new_columns:
            formatted_results.extend(f"  + New Column: {col}" for col in sorted(table_diff.new_columns))

        if table_diff.removed_columns:
            formatted_results.extend(f"  - Removed Column: {col}" for col in sorted(table_diff.removed_columns))

        for col_name, classifier_diff in sorted(table_diff.modified_columns.items()):
            formatted_results.append(f"  * Modified Column: {col_name}")
            if classifier_diff.added:
                formatted_results.append(f"    + Added Classifiers: {', '.join(sorted(classifier_diff.added))}")
            if classifier_diff.removed:
                formatted_results.append(f"    - Removed Classifiers: {', '.join(sorted(classifier_diff.removed))}")

    return formatted_results


def diff_result_to_json(diff_result: YamlDiffResult) -> Dict[str, Any]:
    """Convert YamlDiffResult to JSON-serializable dictionary"""
    return {
        "timestamp": datetime.now().isoformat(),
        "new_tables": sorted(list(diff_result.new_tables)),
        "removed_tables": sorted(list(diff_result.removed_tables)),
        "modified_tables": {
            table_ref: {
                "new_columns": sorted(list(diff.new_columns)),
                "removed_columns": sorted(list(diff.removed_columns)),
                "modified_columns": {
                    col_name: {
                        "added_classifiers": sorted(list(classifier_diff.added)),
                        "removed_classifiers": sorted(list(classifier_diff.removed))
                    }
                    for col_name, classifier_diff in diff.modified_columns.items()
                }
            }
            for table_ref, diff in diff_result.modified_tables.items()
        }
    }


def write_diff_results(diff_result: YamlDiffResult, base_path: Optional[Path] = None) -> Path:
    """
    Write diff results to a JSON file in the specified directory.

    Args:
        diff_result: The diff results to write
        base_path: Optional base path (defaults to dbt/classification/classification_output)

    Returns:
        Path: Path to the created JSON file
    """
    # Set up output directory
    if base_path is None:
        base_path = Path("dbt/classification/classification_output")

    # Create directory if it doesn't exist
    base_path.mkdir(parents=True, exist_ok=True)

    # Generate filename with timestamp
    timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
    file_path = base_path / f"classification_diff_{timestamp}.json"

    # Convert diff result to JSON-serializable format
    json_data = diff_result_to_json(diff_result)

    # Write to file
    with open(file_path, 'w') as f:
        json.dump(json_data, f, indent=2)

    logger.info(f"Wrote diff results to: {file_path}")
    return file_path


def main():
    try:
        file1 = Path("dbt/sdftarget/dbg/assembly.sdf.yml")
        file2 = Path("dbt/sdftarget/dbg/assembly.sdf.yml~")

        max_workers = max(1, mp.cpu_count() - 1)

        logger.info(f"Starting comparison with {max_workers} workers")
        diff_result = compare_yaml_files(file1, file2, max_workers)

        # Write results to JSON file
        output_file = write_diff_results(diff_result)

        # Also print formatted results to console
        formatted_results = format_diff_results(diff_result)
        print("\nDiff Results:")
        for line in formatted_results:
            print(line)

        print(f"\nDetailed results written to: {output_file}")

    except Exception as e:
        logger.error(f"Error in main: {str(e)}")


if __name__ == "__main__":
    main()
