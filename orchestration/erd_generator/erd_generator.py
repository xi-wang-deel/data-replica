from orchestration.utils.snowflake_utils import execute_query
from typing import List, Dict, Any
import yaml
import re
import os
import subprocess
import logging
from pathlib import Path
import argparse
from dotenv import load_dotenv
import shutil
import sys

load_dotenv()
current_dir = Path(__file__).resolve().parent
OUTPUT_DIR = f"{current_dir}/outputs"
SQL_FILE = f"{OUTPUT_DIR}/ddl_statements.sql"
DBML_FILE = f"{OUTPUT_DIR}/erd_creation.dbml"
DBT_MODELS_INFORMATION = f"{current_dir}/sql_queries/dbt_models_information.sql"
SNOWFLAKE_OBJECT_COLUMN_INFOS_FILE = (
    f"{current_dir}/sql_queries/snowflake_object_column_infos.sql"
)

# list of databases to search for columns
DATABASES_LIST = [
    "ANALYTICS",
    "TRANSFORMATION",
    "CUSTOMER_ANALYTICS_REPORTING",
    "OUTBOUND_INTEGRATIONS",
    "PEOPLE_ANALYTICS",
]

logger = logging.getLogger(__name__)
logger.addHandler(logging.StreamHandler())
logger.setLevel(logging.INFO)


def ensure_npm_installed():
    """Check if npm is installed and accessible"""
    try:
        subprocess.run(["npm", "--version"], check=True, capture_output=True)
        return True
    except (subprocess.CalledProcessError, FileNotFoundError):
        logger.error(
            "npm is not installed. Please install Node.js and npm first: https://nodejs.org/"
        )
        sys.exit(1)


def install_npm_package(package_name: str, global_install: bool = True):
    """Install an npm package globally"""
    try:
        cmd = (
            ["npm", "install", "-g", package_name]
            if global_install
            else ["npm", "install", package_name]
        )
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
        ("dbdocs", "dbdocs"),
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
        os.path.expanduser(
            f"%userprofile%\\AppData\\Roaming\\npm\\{binary_name}"
        ),  # Windows
        f"/usr/local/bin/{binary_name}",
        f"/usr/bin/{binary_name}",
        os.path.expanduser(f"~/.nvm/versions/node/*/bin/{binary_name}"),
    ]

    for path in possible_paths:
        if os.path.exists(path):
            return path

        if "*" in path:
            import glob

            matches = glob.glob(path)
            if matches:
                return matches[0]

    raise FileNotFoundError(
        f"Could not find {binary_name} in PATH or common npm locations."
    )


def ensure_dbdocs_access_token_is_defined():
    check_and_install_dependencies()
    dbdocs_token = os.getenv("DBDOCS_TOKEN")
    if dbdocs_token:
        logger.info("✅ dbdocs access token defined in DBDOCS_TOKEN env variable")
        return None

    logger.warning(
        "⚠️ DBDOCS_TOKEN env variable is not defined, please login to dbdocs from your browser:"
    )
    subprocess.run(["dbdocs", "login"], check=True, text=True)
    subprocess.run(["dbdocs", "token", "-r"], check=True, text=True)
    subprocess.run(["dbdocs", "token", "-g"], check=True, text=True)
    input(
        "👉 Set DBDOCS_TOKEN env variable with access token just above and then press enter"
    )
    load_dotenv()
    dbdocs_token = os.getenv("DBDOCS_TOKEN")
    if not dbdocs_token:
        raise ValueError("❌ DBDOCS_TOKEN env variable has not been properly set")
    return None


def list_snowflake_objects(dbt_model_selector: str) -> List[dict[str, Any]]:
    """
    Return the list of all snowflake objects (views and tables) that match the dbt model
    selector in the format database.schema.object.
    ⚠️ Warning️: we assume that the snowflake object's name matches the dbt
    model's name (no use of aliases)
    """

    # if model is selected by name (instead of by filepath), add .sql suffix so that other models that begin with
    # the same name do not get selected
    dbt_model_selector = [
        f"/{elem}.sql" if not re.match(".*/.*", elem) else elem
        for elem in dbt_model_selector
    ]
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
            "node_alias": row.get("NODE_ALIAS"),
            "full_object_name": row.get("FULL_TABLE_NAME"),
            "object_type": row.get("SNOWFLAKE_OBJECT_TYPE"),
            "database": row.get("DATABASE"),
            "schema": row.get("SCHEMA"),
            "file_path": row.get("NODE_FILE_PATH"),
        }
        for row in query_results
    ]


def get_objects_list_column_information(
    snowflake_objects_list: List[Dict],
    selected_columns: str
) -> List[Dict[str, str]]:
    """
    Return the list of all columns of a snowflake object list.
    """
    # create regexp to search for all snowflake objects' columns
    schema_table_regexp = "|".join(
        [
            f"{obj.get('database').upper()}."
            f"{obj.get('schema').upper()}."
            f"{obj.get('node_alias').upper() if obj.get('node_alias') else obj.get('node_name').upper()}"
            for obj in snowflake_objects_list
        ]
    )

    columns_regexp = ".*_ID|.*_KEY|PK|"
    if selected_columns == "all":
        columns_regexp = ".*"

    with (open(SNOWFLAKE_OBJECT_COLUMN_INFOS_FILE, "r") as f):
        template_subquery = f.read().replace(
            "{schema_table_regexp}", schema_table_regexp).replace(
            "{columns_regexp}", columns_regexp)

    unioned_query = str()
    for database in DATABASES_LIST:
        unioned_query = (
            f"{unioned_query} {template_subquery.replace('{database}', database)} "
            f"\n union all \n "
        )
    unioned_query = f"{unioned_query.rsplit('union all', 1)[0]};"

    query_results = execute_query(query=unioned_query, returns_results=True)
    return query_results


def read_model_description_yml_dbt_file(model_path: str) -> Dict[str, Any] | None:
    """
    Read yml model description file of a dbt model
    """

    model_name = model_path.replace(".sql", "").split("/")[-1]

    # model yml file is in the _model_description subfolder
    model_yml_file = model_path.replace(
        f"{model_name}.sql", f"_model_descriptions/{model_name}.yml"
    )
    try:
        with open(model_yml_file, "r") as f:
            try:
                yml_content = yaml.safe_load(f)
            except yaml.YAMLError as e:
                logger.error(f"Error reading yml file {model_yml_file}: {e}")
    except FileNotFoundError:
        logger.warning(
            f"File {model_yml_file} do not exist. Skipping model {model_name}"
        )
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


def get_model_description(yml_content: Dict[str, Any]) -> str | None:
    """
    Extract model description from from yml content
    """
    if not yml_content.get("models"):
        return None
    if not yml_content.get("models")[0].get("description"):
        return None
    return yml_content.get("models")[0].get("description").replace("'", "`").strip()


def get_model_foreign_key(
    yml_content: Dict[str, Any]
) -> Dict[str, Dict[str, str]] | None:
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


def get_table_name_for_node(ref_model, node_list) -> str | None:
    """
        Function to return the Snowflake table name for a given node, in case it has an alias.
        Used with snowflake_objects_list

        Args:
            ref_model (str): The reference model defined in the foreign key meta arg
            node_list (list): List of dictionaries containing node information

        Returns:
            str: The corresponding node_alias for given node_name if found, otherwise returns None
    """
    for node in node_list:
        if node['node_name'] == ref_model:
            return node['node_alias']
    return ref_model


def generate_object_ddl_statement(obj, fk_nodes_schema_mapping, snowflake_objects_list) -> str:
    """
    Generate DDL statement for a given snowflake object
    and its column information
    """

    ddl_statement = (
        f"CREATE OR REPLACE TRANSIENT TABLE "
        f"{obj.get('schema').upper()}."
        f"{obj.get('node_alias').upper() if obj.get('node_alias') else obj.get('node_name').upper()}"
        f" ( \n"
    )
    if obj.get("columns_information"):
        for col in obj.get("columns_information"):
            col_name = col.get("COLUMN_NAME")
            cleaned_comment = col.get("COMMENT").replace("'", "\\'")
            ddl_statement += f"    {col_name} {col.get('DATA_TYPE')} comment '{cleaned_comment}',\n"
    if obj.get("foreign_keys"):
        for fk, ref in obj.get("foreign_keys").items():
            ddl_statement += (
                f"    FOREIGN KEY ({fk.upper()}) REFERENCES "
                f"{fk_nodes_schema_mapping.get(ref.get('ref_model')).upper()}."
                f"{get_table_name_for_node(ref.get('ref_model'), snowflake_objects_list).upper()} "
                f"({ref.get('ref_column').upper()}),\n"
            )
    if obj.get("primary_keys"):
        for pk in obj.get("primary_keys"):
            ddl_statement += f"    PRIMARY KEY ({pk}),\n"

    ddl_statement = "".join(ddl_statement.rsplit(",", 1))
    ddl_statement += ") \n"
    ddl_statement += f"comment = '{obj['model_description']}'\n"
    ddl_statement += ";"
    return ddl_statement


def generate_sql_file_ddl_statements(dbt_model_selector: str, combined_ddl_file: str, selected_columns: str):
    """
    Generate SQL file with combined DDL statements of all dbt models selected
    """

    ddl_list = []
    snowflake_objects_list = list_snowflake_objects(
        dbt_model_selector=dbt_model_selector
    )
    fk_nodes_schema_mapping = {elem.get('node_name'): elem.get('schema') for elem in snowflake_objects_list}
    objects_list_column_information = get_objects_list_column_information(
        snowflake_objects_list=snowflake_objects_list,
        selected_columns=selected_columns
    )
    for obj in snowflake_objects_list:
        yml_content = read_model_description_yml_dbt_file(
            model_path=obj.get("file_path")
        )
        if not yml_content:
            continue

        # retrieve columns for the snowflake object considered in the loop
        object_column_information = [
            col
            for col in objects_list_column_information
            if f"{col.get('TABLE_CATALOG')}.{col.get('TABLE_SCHEMA')}.{col.get('TABLE_NAME')}"
            == f"{obj.get('full_object_name').upper()}"
        ]

        if object_column_information:
            obj["columns_information"] = object_column_information

        foreign_keys_dict = get_model_foreign_key(yml_content=yml_content)
        if foreign_keys_dict:
            # foreign keys of non-selected entities should not be included in ERD because they case the
            # dbml command to fail
            foreign_keys_dict = {
                fk: {
                        'ref_column': value.get("ref_column"),
                        'ref_model': value.get("ref_model"),
                }
                for fk, value in foreign_keys_dict.items()
                if value.get('ref_model') in [elem.get("node_name") for elem in snowflake_objects_list]
            }
            obj["foreign_keys"] = foreign_keys_dict

        primary_keys = get_model_primary_keys(yml_content=yml_content)
        if primary_keys:
            obj["primary_keys"] = primary_keys

        model_description = get_model_description(yml_content=yml_content)
        if model_description:
            obj["model_description"] = model_description

        # if no column is found for a snowflake object then it is not included in the ERD
        # (dbdocs do not support empty entities)
        if obj.get("columns_information"):
            ddl_list.append(generate_object_ddl_statement(
                obj=obj,
                fk_nodes_schema_mapping=fk_nodes_schema_mapping,
                snowflake_objects_list=snowflake_objects_list))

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
            universal_newlines=True,
        )

        # Log stdout in real-time
        for stdout_line in iter(process.stdout.readline, ""):
            logger.info(f"sql2dbml stdout: {stdout_line.strip()}")

        # Wait for the process to complete and get return code
        return_code = process.wait()

        # Read any remaining stderr
        stderr = process.stderr.read()
        if stderr:
            logger.info(f"sql2dbml stderr: {stderr}")

        if return_code != 0:
            raise subprocess.CalledProcessError(
                return_code, process.args, stderr=stderr
            )

        return dml_file
    except subprocess.CalledProcessError as e:
        logger.error(f"Error processing {sql_file}: {e.stderr}")
        return None


def ensure_directory_exists(directory):
    """Ensure that the specified directory exists."""
    if not os.path.exists(directory):
        os.makedirs(directory)


def generate_erd(
    dbt_model_selector: str, dbdocs_project_name: str, dbdocs_project_password: str, selected_columns: str
):
    ensure_dbdocs_access_token_is_defined()
    ensure_directory_exists(OUTPUT_DIR)
    logger.info(f"Output directory: {OUTPUT_DIR}")

    generate_sql_file_ddl_statements(
        dbt_model_selector=dbt_model_selector, combined_ddl_file=SQL_FILE, selected_columns=selected_columns
    )

    run_sql2dbml(sql_file=SQL_FILE, dml_file=DBML_FILE)
    if not os.path.exists(DBML_FILE):
        raise FileNotFoundError(f"DBML file not created at {DBML_FILE}")
    logger.info(f"DBML file created at {DBML_FILE}")

    dbdocs_path = find_npm_binary("dbdocs")
    subprocess.run([dbdocs_path, "validate", DBML_FILE], check=True, text=True)
    subprocess.run(
        [
            dbdocs_path,
            "build",
            DBML_FILE,
            "--project",
            dbdocs_project_name,
            "-p",
            dbdocs_project_password,
        ],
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
        default=os.getenv("DBDOCS_PROJECT_NAME"),
        help="""Set dbdocs project's name to create""",
    )
    parser.add_argument(
        "-p",
        "--password",
        type=str,
        default=os.getenv("DBDOCS_PROJECT_PASSWORD"),
        help="""Set password for dbdocs project protection""",
    )
    parser.add_argument(
        "-s",
        "--select",
        type=str,
        required=True,
        nargs="+",
        help="""Select dbt models (just like a dbt run command). Can be a dbt folder as well""",
    )

    parser.add_argument(
        "-c",
        "--columns",
        type=str,
        default="ids",
        help="""Select columns to be included in the ERD. all: all columns, ids: only primary keys and foreign keys""",
    )

    args = parser.parse_args()
    if not args.project_name:
        raise ValueError(
            "Project name is required, please use -n argument or set DBDOCS_PROJECT_NAME env variable"
        )
    if not args.password:
        raise ValueError(
            "Project password is required, please use -p argument or set DBDOCS_PROJECT_PASSWORD env variable"
        )
    generate_erd(
        dbt_model_selector=args.select,
        dbdocs_project_name=args.project_name,
        dbdocs_project_password=args.password,
        selected_columns=args.columns,
    )


if __name__ == "__main__":
    main()
