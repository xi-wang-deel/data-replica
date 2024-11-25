import os
import json
import attrs
import random
from datetime import datetime, timezone
from typing import Any, Dict, List, Union
from deel_custom_packages.utils.looker_utils import DeelLooker
from deel_custom_packages.utils.decorators import retry
from deel_custom_packages.utils.snowflake_utils import (
    execute_query,
    create_table,
    put_file,
    remove_file_from_stage,
    drop_table,
    FILE_TYPE_MAP,
)
from deel_custom_packages.utils.airflow_utils import is_prod, log
from concurrent.futures import ThreadPoolExecutor, as_completed

from deel_custom_packages.utils.os_utils import OSUtils

ROLE = "LOADER" if is_prod() else "DEVELOPER"
WAREHOUSE = "LOADING" if is_prod() else "DEV"
DB_PREFIX = "" if is_prod() else "DEV_"
CONFIGS = [
    {
        "full_table_name": f"{DB_PREFIX}raw.api.looker_boards",
        "func": "all_boards",
    },
    {
        "full_table_name": f"{DB_PREFIX}raw.api.looker_board_items",
        "func": "all_board_items",
    },
    {
        "full_table_name": f"{DB_PREFIX}raw.api.looker_content_validation",
        "func": "content_validation",
    },
]


class LookerDataGetter(DeelLooker):
    """
    Class that makes a request to a Looker endpoint and stores the data into a Snowflake table.
    It takes the data returned by the make_call() method and converts it into a dictionary.
    The data is uploaded to an internal stage and then inserted using a COPY INTO statement.
    """

    def __init__(
        self,
        full_table_name: str,
        func: str,
        func_kwargs: Dict[str, Any] = None,
        insert_sql_script: str = "sql/copy_data_into_table.sql",
        local_folder: str = "/tmp/",
    ):
        """
        Initialize the LookerBoards class with the provided parameters.

        Args:
            full_table_name (str): Fully qualified SQL table name in the format <db>.<schema>.<table_name>.
            func (str): The Looker SDK method to call.
            func_kwargs (Dict[str, Any], optional): A dictionary containing the parameters for the method call.
            insert_sql_script (str, optional): A SQL script to be used to insert the table.
            local_folder (str, optional): Folder to write the data locally (on Airflow worker FS). Defaults to "/tmp/".

        Raises:
            ValueError: If the provided table name is not in the format <db>.<schema>.<table_name>.
        """
        if func_kwargs is None:
            func_kwargs = {}

        super().__init__(func=func, func_kwargs=func_kwargs)
        table_name_split = full_table_name.split(".")
        if len(table_name_split) != 3:
            raise ValueError(
                "The provided table name is not a fully qualified name. Use: <db>.<schema>.<table_name>."
            )
        self.db, self.schema, self.table_name = table_name_split
        self.full_table_name = full_table_name
        self.insert_sql_script = insert_sql_script
        self.local_folder = local_folder

    def serialize_fields(self, inst: Any, field: Any, value: Any) -> Union[str, Any]:
        """
        Serialize fields to be JSON-compatible.

        Args:
            inst: The instance containing the field.
            field: The field to serialize.
            value: The value of the field to serialize.

        Returns:
            The serialized value, converting datetime objects to ISO format.
        """
        if isinstance(value, datetime):
            return value.isoformat()
        return value

    def results_to_dict(
        self, results: Union[List[Dict[str, Any]], Dict[str, Any]]
    ) -> Union[List[Dict[str, Any]], Dict[str, Any]]:
        """
        Convert results into a dictionary.

        Args:
            results (Union[List[Dict[str, Any]], Dict[str, Any]]): The results to convert.

        Returns:
            Union[List[Dict[str, Any]], Dict[str, Any]]: The converted results.
        """
        ts_now = datetime.now(timezone.utc).isoformat()
        if isinstance(results, list):
            results_dict = []
            for result in results:
                result_row = attrs.asdict(
                    result, value_serializer=self.serialize_fields
                )
                # adds audit for etl run.
                result_row["inserted_at"] = ts_now
                results_dict.append(result_row)
        else:
            results_dict = attrs.asdict(results, value_serializer=self.serialize_fields)
            results_dict["inserted_at"] = ts_now
        return results_dict

    @retry(delay=20)
    def get_data(self) -> List[Dict[str, Any]]:
        """
        Retrieve data by making a request and converting the results to a dictionary.

        Returns:
            List[Dict[str, Any]]: The retrieved data.
        """
        try:
            data = self.make_request()
            return self.results_to_dict(data)
        except Exception:
            log.error(f"Call to {self.func} Failed!!")
            log.error(f"Call arguments: {self.func_kwargs}")
            raise

    def write_to_file(
        self,
        data: Union[List[Dict[str, Any]], Dict[str, Any]],
        filepath: str,
        add_date_to_name: bool = True,
    ) -> str:
        """
        Write data to a JSON file.

        Args:
            data (Union[List[Dict[str, Any]], Dict[str, Any]]): The data to write.
            filepath (str): The path to write the file to.

        Returns:
            str: The full path to the written file.
        """

        file_name_suffix = (
            datetime.now(timezone.utc).strftime("%Y%m%d%H%M%S%s")
            + "_"
            + str(random.randint(1, 10000))
        )

        filename = f"{self.table_name}_{file_name_suffix}.json"
        full_path = os.path.join(filepath, filename)
        with open(full_path, "w") as f:
            json.dump(data, f)
        log.info(f"File written to {full_path}")
        return full_path

    def read_sql_script(self) -> str:
        """
        Read the SQL script from the specified file.

        Returns:
            str: The content of the SQL script.
        """
        current_folder = os.path.dirname(os.path.abspath(__file__))
        sql_path = os.path.join(current_folder, self.insert_sql_script)
        with open(sql_path, "r") as file:
            return file.read()

    def format_sql(self, staged_file: str) -> List[str]:
        """
        Format the SQL script with the appropriate parameters.

        Args:
            staged_file (str): The staged file to insert.

        Returns:
            List[str]: The formatted SQL statements.
        """
        sql = self.read_sql_script()
        formatted_sql = sql.format(
            db=self.db,
            schema=self.schema,
            full_table_name=self.full_table_name,
            staged_file=staged_file,
            file_format=FILE_TYPE_MAP["JSON"],
        )
        return [stmt for stmt in formatted_sql.split(";") if stmt]

    def insert_table(self, staged_file: str):
        """
        Insert data into the table using a SQL script.

        Args:
            staged_file (str): The staged file to insert.

        Returns:
            Any: The result of the query execution.
        """
        sql_statements = self.format_sql(staged_file)
        log.info(f"Loading data to table: {self.full_table_name}")
        return execute_query(
            sql_statements, role=ROLE, warehouse=WAREHOUSE, returns_results=True
        )

    def extract(self) -> str:
        """
        Extract data by making a request and writing the results to a file.

        Returns:
            str: The path to the written file, or an empty string if no data was extracted.
        """
        log.info(f"Extracting data using function: {self.func}.")
        all_boards = self.get_data()
        if all_boards:
            return self.write_to_file(all_boards, self.local_folder)
        return ""

    def load(self, file_to_put: str, drop_first=True):
        """
        Load data into the table by staging the file and executing the insert statement.

        Args:
            file_to_put (str): The file to load.

        Raises:
            RuntimeError: If the insert operation fails.
        """
        staged_file = put_file(file_to_put)
        create_table(
            db=self.db,
            schema=self.schema,
            table_name=self.table_name,
            drop_first=drop_first,
            file_location=staged_file,
            file_type="JSON",
            role=ROLE,
            warehouse=WAREHOUSE,
        )
        res = self.insert_table(staged_file)
        if res[1][0].get("status") == "LOADED":
            log.info("Data successfully loaded. Removing file from Snowflake stage...")
            remove_file_from_stage(staged_file)
        else:
            log.error("Failed to load table!")
            raise RuntimeError(
                f"""The insert to table operation failed.
                COPY INTO STATEMENT STATUS: {res[1][0].get('status', 'UNKNOWN')}."""
            )

        # Remove File from Local File Storage after Processing
        OSUtils.remove_file(file_to_put)

    def execute_etl(self):
        """
        Execute the EL process: extract data, stage the file, and load the data into the table.

        Raises:
            UserWarning: If no data was extracted.
        """
        file_to_put = self.extract()
        if not file_to_put:
            raise UserWarning("No data extracted!")
        self.load(file_to_put=file_to_put)


def get_dashboards():
    kwargs = {"transport_options": {"timeout": 600}}
    LookerDataGetter(
        full_table_name=f"{DB_PREFIX}RAW.api.looker_dashboards",
        func="all_dashboards",
        func_kwargs=kwargs,
    ).execute_etl()
    results = execute_query(
        query=f"select id from {DB_PREFIX}RAW.api.looker_dashboards order by id",
        returns_results=True,
        role=ROLE,
        warehouse=WAREHOUSE,
    )
    ids = [result["ID"] for result in results]
    return ids


def get_dashboard_elements(
    ids: list[str], batch_size: int = 100, threads=5, timeout=900
):
    log.info(timeout)
    TABLE_NAME = f"{DB_PREFIX}raw.api.looker_dashboard_elements"
    batched_ids = [
        ",".join(ids[i : i + batch_size]) for i in range(0, len(ids) + 1, batch_size)
    ]
    files_to_put = []
    with ThreadPoolExecutor(max_workers=threads) as executor:
        tasks = [
            executor.submit(
                lambda x: LookerDataGetter(
                    full_table_name=TABLE_NAME,
                    func="search_dashboard_elements",
                    func_kwargs={
                        "transport_options": {"timeout": timeout},
                        "dashboard_id": x,
                    },
                ).extract(),
                batch,
            )
            for batch in batched_ids
        ]
        for task in as_completed(tasks):
            if task.exception():
                log.info("Killing ALL tasks...")
                executor.shutdown(wait=True, cancel_futures=True)

                log.error("Deleting Files from Airflow Worker..")
                files_to_delete = OSUtils.list_files(
                    path="/tmp", pattern="looker_dashboard_elements*.json"
                )
                for file in files_to_delete:
                    OSUtils.remove_file(file)
                raise RuntimeError(
                    f"ERROR while fetching Dashboard elements from Looker: {task.exception()}"
                )
            else:
                file_path = task.result()
                files_to_put.append(file_path)

    db, schema, table = tuple(TABLE_NAME.split("."))
    drop_table(db=db, schema=schema, table_name=table, role=ROLE, warehouse=WAREHOUSE)
    # TODO: Decouple getting data from the Load part (use Snowflake Data Loader.)
    loader = LookerDataGetter(
        full_table_name=TABLE_NAME,
        func="search_dashboard_elements",
    )
    for file in files_to_put:
        if file:
            loader.load(file, drop_first=False)
