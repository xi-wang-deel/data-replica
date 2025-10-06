import os
import lookml
import logging
from deel_custom_packages.utils.github_utils import GithubUtils
from deel_custom_packages.utils.snowflake_utils import execute_query, create_table
from deel_custom_packages.utils.airflow_utils import is_prod
from deel_custom_packages.utils.aws_utils import Secrets


logging.basicConfig(level=logging.INFO)
log = logging.getLogger(__name__)

RAW_DB = os.getenv("SNOWFLAKE_RAW_DB", "DEV_RAW")
ROLE = "LOADER" if is_prod() else "DEVELOPER"
WAREHOUSE = "LOADING" if is_prod() else "DEV"
API_TOKEN = Secrets.get_secret("GITHUB_AUTH_TOKEN")


def get_looker_file_paths():
    gh_utils = GithubUtils()
    repo = gh_utils.create_github_instance_and_fetch_repo(auth_token=API_TOKEN)
    file_paths = gh_utils.get_repo_file_tree(
        repository=repo, folder_path="looker/views", file_type=".view.lkml"
    )
    return file_paths


def parse_lokml_views(file_paths: list[str]):
    """
    Fetches the content for each file in the list and extracts the view_name and the sql_table_name.
    Returns:
      A list of tuples containing (view_name, sql_table_name)
    """
    data = []
    proj = lookml.Project(repo="letsdeel/data", access_token=API_TOKEN)
    log.info("Parsing .view.lkml files...")
    for file in file_paths:

        # exclude refinements (files starting with '+')
        if not os.path.basename(file).startswith("+"):
            try:
                view = proj.file(file)
                if not list(view.content.views.keys()):
                    log.info(f"No views found in file: {file}.")
                    continue
                view_name = list(view.content.views.keys())[0]
                data.append(
                    [view_name, str(view.content.views[view_name].sql_table_name)]
                )
            except Exception:
                log.error(f"ERROR while processing file: {file}")
                raise
    log.info(f"Parsing complete. Parsed {len(data)} files")
    return data


def insert_snowflake(data: list[tuple[str, str]]):
    schema = "api"
    table_name = "looker_views_sql_table_mapping"
    cols = {
        "view_name": "varchar",
        "sql_table_name": "varchar",
        "inserted_at": "timestamp_ntz default current_timestamp()",
    }
    create_table(
        db=RAW_DB,
        schema=schema,
        table_name=table_name,
        cols_dict=cols,
        drop_first=True,
        role=ROLE,
        warehouse=WAREHOUSE,
    )
    sql_insert = f"""
          insert into {RAW_DB}.{schema}.{table_name}(view_name, sql_table_name) values(%s, %s);
    """
    execute_query(sql_insert, data=data, role=ROLE, warehouse=WAREHOUSE)

    if __name__ == "_main__":
        pass
