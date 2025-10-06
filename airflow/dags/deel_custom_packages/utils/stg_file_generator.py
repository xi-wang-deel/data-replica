import os
import csv
import json
import logging
from datetime import datetime
from typing import List, Dict
from github_utils import GithubUtils
from collections import defaultdict


logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)


class StgFileGenerator:
    def __init__(self, file_path: str, output_directory: str, auth_token: str, github_repository: str,
                 github_branch_name: str, base_branch: str):
        self.file_path = file_path
        self.output_directory = output_directory
        self.auth_token = auth_token
        self.github_repository = github_repository
        self.github_branch_name = github_branch_name
        self.base_branch = base_branch

    """
    This is the StgFileGenerator class. It currently takes an input csv file with a row per table and a json object
        of columns. It then generates a stg file + yml file for each table, creates a branch in the specified repo,
        creates a commit for each pair of files, and then pushes those commits to a branch in the specified
        Github repository.

    To Do
        1) Create a function to either fetch the dataset from Snowflake, or take a table list as an input and fetch the
            required object.
        2) Currently, I'm creating docs references in the yml file but I'm not create corresponding doc blocks with
            documentation in the .md files. I need to solve the to do in #2 first, before doing this.
        3) Change YAML generation to yaml package
        4) Ideally, I'd like to do 2 things to put this into action.
            4.1) Hook this up to Martin's new fivetran publication DAG to immediately create stg / yml files
                after ingestion.
            4.2) Create a pipeline in Snowflake to include all tables in raw, the json column object, and a reference
                to a corresponding stg table, if it exists. That would make this pipeline much easier to follow.
    """

    def read_csv_data(self) -> List[Dict]:
        """
        The read_csv_data function reads the provided csv into a list of dictionaries. One dict per table.
        """
        rows = []

        try:
            with open(self.file_path, 'r', encoding='utf-8') as csvfile:
                reader = csv.DictReader(csvfile)
                for row in reader:
                    columns = row["COLUMNS"]
                    columns_clean = json.loads(columns)
                    table_id = row["TABLE_ID"]
                    table_reference = row["TABLE_REFERENCE"]

                    rows_dict = {
                        "table_id": table_id,
                        "table_reference": table_reference,
                        "columns": columns_clean,
                    }

                    rows.append(rows_dict)

        except FileNotFoundError:
            logger.error(f"File not found: {self.file_path}")
        except json.JSONDecodeError as e:
            logger.error(f"Invalid JSON in columns: {e}")
        except Exception as e:
            logger.error(f"Error reading CSV data: {e}")

        return rows

    def flatten_dict(self, data: List[Dict]) -> List[Dict]:
        """
        The flatten_dict function takes the read_csv_data output as an input, and flattens the column dictionary.
            The output of this function is a list with one row per column per table.
        """
        flattened_rows = []

        try:
            for row in data:
                table_id = row["table_id"]
                table_reference = row["table_reference"].lower()
                columns = row["columns"]["columns"]

                for column_dict in columns:
                    flattened_row = {
                        "table_id": table_id,
                        "table_reference": table_reference,
                    }
                    flattened_row.update(column_dict)
                    flattened_rows.append(flattened_row)

        except KeyError as e:
            logger.error(f"Missing key in data: {e}")
        except Exception as e:
            logger.error(f"Error flattening dictionary: {e}")

        return flattened_rows

    def generate_sql_file(self, file_path: str, rows: List[Dict]):
        """
        The generate_sql_file function is responsible for generating the .sql file for the staging model for each table.
            It takes the input from flatten_dict and writes the sql to the file.
        """
        try:
            # Extract relevant information from rows
            table_reference = rows[0]["table_reference"].lower()
            schema_name, table_name = table_reference.split(".")[-2:]
            file_name = f"stg_{schema_name}__{table_name}.sql"

            # Group columns by column type
            column_groups = {
                "Primary Key": [],
                "IDs": [],
                "Strings": [],
                "Numerics": [],
                "Booleans": [],
                "Dates": [],
                "Timestamps": [],
                "Semi-structured data": []
            }

            for row in rows:
                column_name = row["column_name"].lower()
                column_type = row["column_type"]

                if column_type == "PRIMARY_KEY":
                    column_groups["Primary Key"].append(column_name)
                elif column_type == "ID":
                    column_groups["IDs"].append(column_name)
                elif column_type in ["TEXT", "VARCHAR", "CHAR"]:
                    column_groups["Strings"].append(column_name)
                elif column_type in ["NUMBER", "DECIMAL", "FLOAT", "INTEGER"]:
                    column_groups["Numerics"].append(column_name)
                elif column_type == "BOOLEAN":
                    column_groups["Booleans"].append(column_name)
                elif column_type == "DATE":
                    column_groups["Dates"].append(column_name)
                elif column_type in ["TIMESTAMP", "TIMESTAMP_TZ", "TIMESTAMP_NTZ"]:
                    column_groups["Timestamps"].append(column_name)
                elif column_type == "VARIANT":
                    column_groups["Semi-structured data"].append(column_name)
                else:
                    raise ValueError(f"Unknown data type: {column_type}")

            # Generate the SQL content
            sql_content = f"""--{file_name}

{{{{
    config(
        materialized = 'view',
        schema = '{schema_name}',
        tags = ['hourly']
    )
}}}}

with final as (
    select
        """
            all_columns = []
            for column_type, columns in column_groups.items():
                if columns:
                    sql_content += f"        -- {column_type}\n"
                    for column in columns:
                        sql_content += f"        {column},\n"
                        all_columns.append(column)
                    sql_content += "\n"

            # Remove the trailing comma from the last column
            sql_content = sql_content.rstrip(",\n") + "\n"

            sql_content += f"""    from {{{{ source('{schema_name}', '{table_name}') }}}}
    where
        _fivetran_deleted = false
)

select *
from final
"""

            # Write the SQL content to the file
            with open(file_path, "w") as sql_file:
                sql_file.write(sql_content)

        except KeyError as e:
            logger.error(f"Missing key in rows data: {e}")
        except IOError as e:
            logger.error(f"Error writing SQL file: {e}")
        except ValueError as e:
            logger.error(f"Error writing SQL file: {e}")
        except Exception as e:
            logger.error(f"Error generating SQL file: {e}")

    def generate_yaml_file(self, file_path: str, rows: List[Dict]):
        """
        The generate_yml_file function is responsible for generating the .yml file for the staging model for each table.
            It takes the input from flatten_dict and writes the yml to the file.
        """
        try:
            # Extract relevant information from rows
            table_reference = rows[0]["table_reference"].lower()
            schema_name, table_name = table_reference.split(".")[-2:]
            model_name = f"stg_{schema_name}__{table_name}".lower()
            source_name = f"{schema_name}.{table_name}".lower()

            # Find the primary key column
            primary_key_column = None
            for row in rows:
                if row["column_type"] == "PRIMARY_KEY":
                    primary_key_column = row
                    break

            # Generate the YAML content
            yaml_content = f"""version: 2

models:
    - name: {model_name}
      description: |
        Data Owner: TBD, TBD

        DEV Owner: TBD

        This staging file is for preparing the {source_name} for downstream data modeling.

      columns:
        """

            # Generate column entries
            for row in rows:
                column_name = row["column_name"].lower()
                doc_block_reference = f'{{{{ doc("stg_{schema_name}__{table_name}__{column_name}") }}}}'

                if row == primary_key_column:
                    yaml_content += f"""      - name: {column_name}
                description: |
                  {doc_block_reference}
                tests:
                  - unique
                  - not_null

        """
                else:
                    yaml_content += f"""      - name: {column_name}
                description: |
                  {doc_block_reference}

        """

            # Write the YAML content to the file
            with open(file_path, "w") as yaml_file:
                yaml_file.write(yaml_content)

        except KeyError as e:
            logger.error(f"Missing key in rows data: {e}")
        except IOError as e:
            logger.error(f"Error writing YAML file: {e}")
        except Exception as e:
            logger.error(f"Error generating YAML file: {e}")

    def generate_files(self, flattened_data: List[Dict]):
        """
        The generate_files function uses the 2 prior methods (generate_sql_file and generate_yml_file) to generate the
            necessary files. In addition, it inits a Github instance, creates a new branch in the specified repo, and
            commits the files in pairs, to the branch.
        """
        github_utils = GithubUtils()
        repo = github_utils.create_github_instance_and_fetch_repo(auth_token=self.auth_token,
                                                                  github_repository=self.github_repository)
        github_utils.create_github_branch(repo, self.github_branch_name, self.base_branch)

        table_data = defaultdict(list)

        try:
            for row in flattened_data:
                table_reference = row["table_reference"]
                table_data[table_reference].append(row)

            for table_reference, rows in table_data.items():
                schema_name, table_name = table_reference.split(".")[-2:]
                file_prefix = f"stg_{schema_name}__{table_name}"

                # Determine the output directory based on the schema name
                output_dir = os.path.join("dbt", "models", "transformation", "staging", schema_name, "")
                if not os.path.exists(output_dir):
                    output_dir = os.path.join("dbt", "models", "transformation", "staging",
                                              "_stg_file_generator_misc_output", "")
                    os.makedirs(output_dir, exist_ok=True)

                sql_file_path = os.path.join(output_dir, f"{file_prefix}.sql")
                yaml_file_path = os.path.join(output_dir, f"{file_prefix}.yml")

                self.generate_sql_file(sql_file_path, rows)
                self.generate_yaml_file(yaml_file_path, rows)

                commit_msg = f"Add {file_prefix}.sql and {file_prefix}.yml"
                file_name_list = [sql_file_path, yaml_file_path]
                file_path_list = [os.path.join(output_dir, f"{file_prefix}.sql"),
                                  os.path.join(output_dir, f"{file_prefix}.yml")]

                gh_commit_pusher = github_utils.GithubCommitPush(repo, commit_msg, file_name_list, file_path_list,
                                                                 self.github_branch_name)
                gh_commit_pusher.execute_actions()

        except KeyError as e:
            logger.error(f"Missing key in flattened data: {e}")
        except Exception as e:
            logger.error(f"Error generating files: {e}")

    def execute_generator(self):
        """
        The execute_generator function executes the prior functions in a single method,
            so the class is easier to use.
        """
        data = self.read_csv_data()
        flattened_data = self.flatten_dict(data)
        self.generate_files(flattened_data)


if __name__ == "__main__":
    # Calling main Class to generate stg files from the test csv
    file_path = '/Users/elijahevans/PycharmProjects/data/airflow/dags/deel_custom_packages/utils/' \
                'stg_file_generator_files/new_tables_w_column_object.csv'
    output_directory = '/Users/elijahevans/PycharmProjects/data/airflow/dags/deel_custom_packages/utils/' \
                       'stg_file_generator_files/output'

    current_datetime = datetime.now().strftime("%Y%m%d%H%M%S")

    auth_token = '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'
    github_repository = 'elijah-evans-deel/github_util_test'
    github_branch_name = f"stg_file_generation_{current_datetime}"
    base_branch = 'main'

    generator = StgFileGenerator(
        file_path,
        output_directory,
        auth_token,
        github_repository,
        github_branch_name,
        base_branch
    )
    generator.execute_generator()
