import os
import yaml
import argparse
import traceback
from tabulate import tabulate
from typing import List, Dict, Optional, Tuple
from orchestration.utils.snowflake_utils import execute_query


def parse_cli_args():
    """Parses command line arguments for the script using subparsers."""
    parser = argparse.ArgumentParser(
        description="A script for comparing dev and production outputs."
    )

    this_dir = os.path.dirname(os.path.abspath(__file__))
    default_config = os.path.join(this_dir, "dev_vs_prod_comparison.yml")

    subparsers = parser.add_subparsers(dest="command", help="Available commands")

    clone_parser = subparsers.add_parser("clone", help="Clone prod → dev using default config")
    clone_parser.set_defaults(config_path=default_config)

    parser.add_argument(
        "--config_path",
        type=str,
        default=default_config,
        help=f"Path to YAML config (default: {default_config})"
    )

    return parser.parse_args()


def load_spec(path: str) -> Tuple[Dict, str, str, List[str], List[str], List[str]]:
    print(f"Loading config yml from {os.path.abspath(path)}")
    if not os.path.exists(path):
        raise FileNotFoundError(f"Config yml file not found: {path}")

    with open(path, "r") as f:
        spec = yaml.safe_load(f)

    model = spec.get("model")
    dev_model = spec.get("dev_model", model)
    fields = spec.get("field")
    measures = spec.get("measure")
    group = spec.get("group")

    if not model or not fields or not measures:
        raise ValueError("YAML must include 'model', 'field', and 'measure'")

    if len(fields) != len(measures):
        raise ValueError("'field' and 'measure' must be the same length")

    # enforcing sandbox rule - rejecting dev databases
    dev_db = spec.get("dev_database")
    if dev_db:
        if "dev" in dev_db.lower() and not dev_db.lower().startswith("sandbox_"):
            raise ValueError(
                f"Invalid dev_database '{dev_db}'. "
                f"Please use a sandbox database instead of dev database"
            )

    return spec, model, dev_model, fields, measures, group


def execute_ddl_query(spec: Dict, model: str):
    """
    Executes the DDL query to drop and clone the specified table.
    """
    print(f"Executing DDL query to drop and clone the table: {model}")

    sql_query = (f" CREATE OR REPLACE TRANSIENT TABLE {spec['dev_database']}.{spec['schema']}.{model} "
                 f"CLONE {spec['database']}.{spec['schema']}.{model};")
    print(f"Executing: {sql_query}")

    execute_query(sql_query, returns_results=False)

    print("DDL query executed successfully.")


def build_sql(fq_model: str, field: str, measure: str, group: Optional[str] = None) -> Tuple[str, str]:

    alias = f"{measure}_{field}".lower()
    measure = measure.strip().lower()

    select_groups = f"{group}, " if group else ""
    group_clause = f" group by {group}" if group else ""

    if measure == "sum":
        sql = f"select {select_groups}sum({field}) as {alias} from {fq_model}{group_clause}"
    elif measure == "count":
        sql = f"select {select_groups}count({field}) as {alias} from {fq_model}{group_clause}"
    elif measure == "count_if":
        sql = f"select {select_groups}count_if({field}) as {alias} from {fq_model}{group_clause}"
    elif measure in {"distinct_count"}:
        sql = f"select {select_groups}count(distinct {field}) as {alias} from {fq_model}{group_clause}"
    else:
        raise ValueError(f"Unsupported measure: {measure}")

    return sql, alias


def compare_aggregates(config_path: str | None = None) -> None:
    if config_path is None:
        this_dir = os.path.dirname(os.path.abspath(__file__))
        config_path = os.path.join(this_dir, "dev_vs_prod_comparison.yml")

    try:
        spec, model, dev_model, fields, measures, group = load_spec(config_path)
    except Exception as e:
        print(f" Failed to load config: {e}")
        traceback.print_exc()
        return

    # Normalize group: allow string or list
    if isinstance(group, list):
        group_expr = ", ".join(group)
    else:
        group_expr = group

    try:
        dev_fq = f"{spec['dev_database']}.{spec['schema']}.{model}"
        prod_fq = f"{spec['database']}.{spec['schema']}.{model}"
    except KeyError:
        print(" Missing 'database' or 'schema' in the YAML.")
        return

    print("\n Comparing models:")
    print(f"  DEV  → {dev_fq}")
    print(f"  PROD → {prod_fq}\n")

    for field, measure in zip(fields, measures):
        dev_sql, alias = build_sql(dev_fq, field, measure, group_expr)
        prod_sql, _ = build_sql(prod_fq, field, measure, group_expr)

        dev_rows = execute_query(dev_sql, returns_results=True)
        prod_rows = execute_query(prod_sql, returns_results=True)

        dev_rows = [{k.lower(): v for k, v in row.items()} for row in dev_rows]
        prod_rows = [{k.lower(): v for k, v in row.items()} for row in prod_rows]

        if group_expr:  # --- GROUPED OUTPUT ---
            # Key by group column(s)
            group_cols = [c for c in dev_rows[0].keys() if c != alias] if dev_rows else []
            dev_map = {tuple(row[col] for col in group_cols): row[alias] for row in dev_rows}
            prod_map = {tuple(row[col] for col in group_cols): row[alias] for row in prod_rows}

            # Merge keys from both DEV and PROD results
            all_keys = list(set(dev_map) | set(prod_map))

            # Null-safe sort: convert None to a string 'NULL' for sorting
            all_keys.sort(key=lambda k: tuple('NULL' if v is None else str(v) for v in k))

            table_data = []
            for key in all_keys:
                dev_val = dev_map.get(key)
                prod_val = prod_map.get(key)
                delta = (dev_val - prod_val) if (dev_val is not None and prod_val is not None) else None
                table_data.append([*key, dev_val, prod_val, delta])

            headers = [*group_cols, "DEV", "PROD", "Δ"]
            print(f"\nField: {field} ({measure})")
            print(tabulate(table_data, headers=headers, tablefmt="github"))
        else:  # --- SINGLE ROW OUTPUT ---
            dev_val = float(dev_rows[0][alias]) if dev_rows else None
            prod_val = float(prod_rows[0][alias]) if prod_rows else None
            delta = (dev_val - prod_val) if (dev_val is not None and prod_val is not None) else None

            print(f"Field(s): {field}({measure})")
            print(f"   Development: {dev_val}")
            print(f"   Production:  {prod_val}")
            print(f"   Difference:  {delta}\n")


def main():

    args = parse_cli_args()

    if args.command == "clone":
        try:
            spec, model, _, _, _, _ = load_spec(args.config_path)
            execute_ddl_query(spec, model)
        except (FileNotFoundError, ValueError) as e:
            print(f"An error occurred: {e}")
    else:
        # default: compare
        compare_aggregates(config_path=args.config_path)
