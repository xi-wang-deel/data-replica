from orchestration.utils.snowflake_utils import execute_query
from typing import List, Dict, Any
import yaml
import re
import os
import subprocess
import logging
from pathlib import Path
import argparse
import shutil
import sys

DEFAULT_DBDOCS_PROJECT_NAME = "ERD Test"

current_dir = Path(__file__).resolve().parent
OUTPUT_DIR = f"{current_dir}/outputs"
SQL_FILE = f"{OUTPUT_DIR}/ddl_statements.sql"
DBML_FILE = f"{OUTPUT_DIR}/erd_creation.dbml"
DBT_MODELS_INFORMATION = f"{current_dir}/sql_queries/dbt_models_information.sql"
SNOWFLAKE_OBJECT_COLUMN_INFOS_FILE = f"{current_dir}/sql_queries/snowflake_object_column_infos.sql"

logger = logging.getLogger(__name__)
logger.addHandler(logging.StreamHandler())
logger.setLevel(logging.INFO)


def ensure_npm_installed():
    """Check if npm is installed and accessible"""
    try:
        subprocess.run(["npm", "--version"], check=True, capture_output=True)
        return True
    except (subprocess.CalledProcessError, FileNotFoundError):
        logger.error("npm is not installed. Please install Node.js and npm first: https://nodejs.org/")
        sys.exit(1)


def install_npm_package(package_name: str, global_install: bool = True):
    """Install an npm package globally"""
    try:
        cmd = ["npm", "install", "-g", package_name] if global_install else ["npm", "install", package_name]
        subprocess.run(cmd, check=True, capture_output=True, text=True)
        logger.info(f"Successfully installed {package_name}")
    except subprocess.CalledProcessError as e:
        logger.error(f"Failed to install {package_name}: {e.stderr}")
        sys.exit(1)


def check_and_install_dependencies():
    """Check if required npm packages are installed and install if missing"""
    ensure_npm_installed()
    packages = [
        ("@dbml/cli", "sql2dbml"),  # (package name, binary name)
        ("dbdocs", "dbdocs")
    ]

    for package, binary in packages:
        try:
            subprocess.run([binary, "--version"], check=True, capture_output=True)
            logger.info(f"{binary} is already installed")
        except (subprocess.CalledProcessError, FileNotFoundError):
            logger.info(f"{binary} not found, installing {package}...")
            install_npm_package(package)


def find_npm_binary(binary_name: str) -> str:
    """Find the path to an npm binary, checking both global and local installations"""
    path_binary = shutil.which(binary_name)
    if path_binary:
        return path_binary

    possible_paths = [
        os.path.expanduser(f"~/.npm-global/bin/{binary_name}"),
        os.path.expanduser(f"%userprofile%\\AppData\\Roaming\\npm\\{binary_name}"),  # Windows
        f"/usr/local/bin/{binary_name}",
        f"/usr/bin/{binary_name}",
        os.path.expanduser(f"~/.nvm/versions/node/*/bin/{binary_name}")
    ]

    for path in possible_paths:
        if os.path.exists(path):
            return path

        if '*' in path:
            import glob
            matches = glob.glob(path)
            if matches:
                return matches[0]

    raise FileNotFoundError(f"Could not find {binary_name} in PATH or common npm locations.")


def list_snowflake_objects(dbt_model_selector: str) -> List[dict[str, Any]]:
    """
    Return the list of all snowflake objects (views and tables) that match the dbt model
    selector in the format database.schema.object.
    ⚠️ Warning️: we assume that the snowflake object's name matches the dbt
    model's name (no use of aliases)
    """

    # create a regexp that will be used to find all dbt nodes which names are
    # included in the dbt_model_selector variable
    dbt_model_selector_regexp = ".*" + ".*|.*".join(dbt_model_selector) + ".*"

    with open(DBT_MODELS_INFORMATION, "r") as f:
        query = f.read()
        query = query.replace("{dbt_model_selector_regexp}", dbt_model_selector_regexp)

    query_results = execute_query(query=query, returns_results=True)
    logger.info(f"Read snowflake objects for dbt models: {dbt_model_selector}")
    return [
        {
            "node_name": row.get("NODE_NAME"),
            "full_object_name": row.get("FULL_TABLE_NAME"),
            "object_type": row.get("SNOWFLAKE_OBJECT_TYPE"),
            "database": row.get("DATABASE"),
            "schema": row.get("SCHEMA"),
            "file_path": row.get("NODE_FILE_PATH"),
        }
        for row in query_results
    ]


def get_object_column_information(object: Dict[str, Any]) -> List[Dict[str, str]]:
    """
    Return the list of all columns of a snowflake object.
    """
    with open(SNOWFLAKE_OBJECT_COLUMN_INFOS_FILE, "r") as f:
        query = f.read()
        query = query.replace("{database}", object.get("database"))
        query = query.replace("{schema}", object.get("schema").upper())
        query = query.replace("{node_name}", object.get("node_name").upper())
    query_results = execute_query(query=query, returns_results=True)
    logger.info(f"Read all columns for snowflake object {object.get('node_name')}")
    return query_results


def read_model_description_yml_dbt_file(model_path: str) -> Dict[str, Any] | None:
    """
    Read yml model description file of a dbt model
    """

    model_name = model_path.replace(".sql", "").split("/")[-1]

    # model yml file is in the _model_description subfolder
    model_yml_file = model_path.replace(f"{model_name}.sql", f"_model_descriptions/{model_name}.yml")
    try:
        with open(model_yml_file, "r") as f:
            try:
                yml_content = yaml.safe_load(f)
            except yaml.YAMLError as e:
                logger.error(f"Error reading yml file {model_yml_file}: {e}")
    except FileNotFoundError:
        logger.warning(f"File {model_yml_file} do not exist. Skipping model {model_name}")
        return None
    logger.info(f"Read yml description file for {model_name}")
    return yml_content


def get_model_primary_keys(yml_content: Dict[str, Any]) -> List[str] | None:
    """
    Extract primary keys information from yml content
    """
    primary_keys_list = []
    if not yml_content.get("models"):
        return None
    if not yml_content.get("models")[0].get("columns"):
        return None
    columns = yml_content.get("models")[0].get("columns")
    for column in columns:
        data_tests = column.get("data_tests")
        if data_tests:
            if "unique" in data_tests and "not_null" in data_tests:
                primary_keys_list.append(column.get("name"))
    return primary_keys_list


def get_model_foreign_key(yml_content: Dict[str, Any]) -> Dict[str, Dict[str, str]] | None:
    """
    Extract foreign keys information from yml content
    """
    foreign_keys_dict = {}
    if not yml_content.get("models"):
        return None
    if not yml_content.get("models")[0].get("columns"):
        return None
    columns = yml_content.get("models")[0].get("columns")
    for column in columns:
        if not column.get("meta", {}).get("foreign_key"):
            continue
        fk_list = column.get("meta", {}).get("foreign_key")
        for fk in fk_list:
            # ref_model looks like this: ref('model_name') so we want to extract the model_name from it.
            # we choose to use this naming to mimic the behavior of dbt constraints starting from v1.9
            # https://docs.getdbt.com/reference/resource-properties/constraints#defining-constraints
            match_model_ref = re.search(r"ref\('(.+?)'\)", fk.get("ref_model"))
            if match_model_ref:
                foreign_keys_dict[column.get("name")] = {
                    "ref_model": match_model_ref.group(1),
                    "ref_column": fk.get("ref_column"),
                }
    return foreign_keys_dict


def generate_object_ddl_statement(obj) -> str:
    """
    Generate DDL statement for a given snowflake object
    and its column information
    """
    ddl_statement = f"CREATE OR REPLACE TRANSIENT TABLE " f"{obj.get('node_name').upper()} ( \n"
    if obj.get("columns_information"):
        for col in obj.get("columns_information"):
            col_name = col.get("COLUMN_NAME")
            ddl_statement += f"    {col_name} {col.get('DATA_TYPE')},\n"
    if obj.get("foreign_keys"):
        for fk, ref in obj.get("foreign_keys").items():
            ddl_statement += (
                f"    FOREIGN KEY ({fk.upper()}) REFERENCES "
                f"{ref.get('ref_model').upper()} "
                f"({ref.get('ref_column').upper()}),\n"
            )
    if obj.get("primary_keys"):
        for pk in obj.get("primary_keys"):
            ddl_statement += f"    PRIMARY KEY ({pk}),\n"

    ddl_statement = "".join(ddl_statement.rsplit(",", 1))
    ddl_statement += ");"
    return ddl_statement


def generate_sql_file_ddl_statements(dbt_model_selector: str, combined_ddl_file: str):
    """
    Generate SQL file with combined DDL statements of all dbt models selected
    """

    ddl_list = []
    snowflake_objects_list = list_snowflake_objects(dbt_model_selector=dbt_model_selector)

    for obj in snowflake_objects_list:
        yml_content = read_model_description_yml_dbt_file(model_path=obj.get("file_path"))
        if not yml_content:
            continue

        object_column_information = get_object_column_information(object=obj)
        if object_column_information:
            obj["columns_information"] = object_column_information

        foreign_keys_dict = get_model_foreign_key(yml_content=yml_content)
        if foreign_keys_dict:
            obj["foreign_keys"] = foreign_keys_dict

        primary_keys = get_model_primary_keys(yml_content=yml_content)
        if primary_keys:
            obj["primary_keys"] = primary_keys

        ddl_list.append(generate_object_ddl_statement(obj=obj))

    with open(combined_ddl_file, "w") as f:
        for ddl in ddl_list:
            f.write(ddl)
            f.write("\n")
    logger.info(f"Generated SQL file with combined DDL statements: {combined_ddl_file}")


def run_sql2dbml(sql_file, dml_file):
    try:
        sql2dbml_path = find_npm_binary("sql2dbml")
        process = subprocess.Popen(
            [sql2dbml_path, sql_file, "--snowflake", "-o", dml_file],
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            text=True,
            universal_newlines=True
        )

        # Log stdout in real-time
        for stdout_line in iter(process.stdout.readline, ''):
            logger.info(f"sql2dbml stdout: {stdout_line.strip()}")

        # Wait for the process to complete and get return code
        return_code = process.wait()

        # Read any remaining stderr
        stderr = process.stderr.read()
        if stderr:
            logger.info(f"sql2dbml stderr: {stderr}")

        if return_code != 0:
            raise subprocess.CalledProcessError(return_code, process.args, stderr=stderr)

        return dml_file
    except subprocess.CalledProcessError as e:
        logger.error(f"Error processing {sql_file}: {e.stderr}")
        return None


def ensure_directory_exists(directory):
    """Ensure that the specified directory exists."""
    if not os.path.exists(directory):
        os.makedirs(directory)


def generate_erd_generator(dbt_model_selector: str, dbdocs_project_name: str, dbdocs_project_password: str):
    check_and_install_dependencies()
    ensure_directory_exists(OUTPUT_DIR)
    logger.info(f"Output directory: {OUTPUT_DIR}")

    generate_sql_file_ddl_statements(dbt_model_selector=dbt_model_selector, combined_ddl_file=SQL_FILE)

    run_sql2dbml(sql_file=SQL_FILE, dml_file=DBML_FILE)
    if not os.path.exists(DBML_FILE):
        raise FileNotFoundError(f"DBML file not created at {DBML_FILE}")
    logger.info(f"DBML file created at {DBML_FILE}")

    dbdocs_path = find_npm_binary("dbdocs")
    subprocess.run([dbdocs_path, "login"], check=True, text=True)
    subprocess.run([dbdocs_path, "validate", DBML_FILE], check=True, text=True)
    subprocess.run(
        [dbdocs_path, "build", DBML_FILE, "--project", dbdocs_project_name, "-p", dbdocs_project_password],
        check=True,
        text=True,
    )
    subprocess.run([dbdocs_path, "logout"], check=True, text=True)
    subprocess.run(["rm", "-rf", f"{OUTPUT_DIR}/"], check=True, text=True)


def main():
    parser = argparse.ArgumentParser(description="Generate ERD for selected dbt models")

    parser.add_argument(
        "-n",
        "--project-name",
        type=str,
        default=DEFAULT_DBDOCS_PROJECT_NAME,
        help="""Set dbdocs project's name to create""",
    )
    parser.add_argument(
        "-p",
        "--password",
        type=str,
        help="""Set password for dbdocs project protection""",
        required=True,
    )
    parser.add_argument(
        "-s",
        "--select",
        type=str,
        required=True,
        nargs="+",
        help="""Select dbt models (just like a dbt run command). Can be a dbt folder as well""",
    )

    args = parser.parse_args()
    generate_erd_generator(
        dbt_model_selector=args.select,
        dbdocs_project_name=args.project_name,
        dbdocs_project_password=args.password,
    )


if __name__ == "__main__":
    main()
