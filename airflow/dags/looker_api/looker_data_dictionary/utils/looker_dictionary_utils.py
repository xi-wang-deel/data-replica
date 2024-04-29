import json
import itertools
from looker_sdk.sdk.api40.models import LookmlModelExploreField
from deel_custom_packages.utils.snowflake_utils import (
    execute_query,
    create_table,
)
from deel_custom_packages.utils.looker_utils import DeelLooker
import logging
from concurrent.futures import ThreadPoolExecutor
from airflow.models import Variable

IS_PROD = Variable.get("is_prod", "false")
DB_PREFIX = ""
ROLE = "LOADER"
WAREHOUSE = "LOADING"

if IS_PROD == "false":
    DB_PREFIX = "DEV_"
    ROLE = "DEVELOPER"
    WAREHOUSE = "DEV"


def slice_iterator(iterator, chunk_size=16384):
    """
    Slice an iterator into chunks.

    Parameters:
    - iterator: The iterator to be sliced.
    - chunk_size: The size of each chunk.

    Returns:
    - Iterator containing slices of specified size.
    """
    while True:
        chunk = list(itertools.islice(iterator, chunk_size))
        if not chunk:
            break
        yield chunk


def get_column_dict() -> dict:
    headers = ["model_name", "explore_name"] + list(
        vars(LookmlModelExploreField()).keys()
    )
    return {col: "varchar" for col in headers}


def prepare_table() -> None:
    """drops and re-creates the looker_data_dictionary table."""
    cols = get_column_dict()
    cols["inserted_at"] = "timestamp_ntz default current_timestamp()"
    create_table(
        db=f"{DB_PREFIX}raw",
        schema="data_observability",
        table_name="looker_data_dictionary",
        cols_dict=cols,
        drop_first=True,
        role=ROLE,
        warehouse=WAREHOUSE,
    )


def parse_fields(model_name: str, explore_name: str, field: dict) -> tuple[str]:
    """Parses and formats dimensions/measures fields.

    Converts empty values to None. Serializes 'sql_case' and 'filters' dictionaries to JSON.
    Converts objects with '__dict__' attribute to string representation.

    Returns a tuple containing model name, explore name, and formatted field values.
    """
    for k, v in dict(field).items():
        if not v:
            field[k] = None
        elif k == "sql_case":
            field[k] = json.dumps(
                [
                    {"value": sql_case.value, "condition": sql_case.condition}
                    for sql_case in v
                ]
            )
        elif k == "filters" and v:
            field[k] = json.dumps(
                [{"field": filter.field, "condition": filter.condition} for filter in v]
            )
        elif hasattr(v, "__dict__"):
            field[k] = str(vars(v))
        else:
            field[k] = str(v)
    return (model_name, explore_name, *(field.values()))


def get_parsed_fields(
    model_name: str, explore_name: str, fields_list: list[dict]
) -> list[tuple]:
    """
    Wrapper function to parse measure/dimension fields.
    Returns a list of tuples representing rows.
    """
    return [
        parse_fields(model_name, explore_name, vars(field)) for field in fields_list
    ]


def get_all_models_and_explores():
    """
    Fetches all models and explores present in the Looker instance.

    This method sends a request to the Looker instance to retrieve information
    about all models and their corresponding explores in LookML format. The
    resulting data includes the name of each model and a list of explores
    associated with each model.

    Returns:
    - A dictionary containing information about all models and their explores
      in LookML format.

    Note:
    The function logs the information retrieval process using the 'all_lookml_models'
    endpoint and the specified fields 'name, explores'. The retrieved data is
    returned for further processing.
    """
    sdk = DeelLooker()._authenticate()
    logging.info("Getting all lokml models...")
    all_models = sdk.all_lookml_models(fields="name, explores")
    return all_models


def get_field_values(model_name, explore_name, sdk):
    """
    Retrieve field values for a specified LookML model and explore using the Looker SDK.

    Parameters:
    - model_name (str): Name of the LookML model.
    - explore_name (str): Name of the explore within the specified model.
    - sdk: Looker SDK instance.

    Returns:
    - List of tuples with details for dimensions and measures, including type, view label,
      short label, data type, description, SQL expression, LookML link, full label, label,
      times used, original view, view, view label, field name, field group label, SQL case
      details, and filter details.

    Note:
    The function logs the retrieval process, fetching field details for dimensions and
    measures in the specified model and explore. The results are formatted and returned as
    a list of tuples representing field details.
    """
    logging.info(
        f"Getting filed values for model {model_name}, explore: {explore_name}..."
    )
    # sdk = authenticate()
    fields = sdk.lookml_model_explore(
        model_name, explore_name, fields="id, name, description, fields, filter"
    )

    measures = get_parsed_fields(model_name, explore_name, fields.fields.measures)
    dimensions = get_parsed_fields(model_name, explore_name, fields.fields.dimensions)

    return dimensions + measures


def insert_snowflake(data):
    """Inserts data into snowflake"""

    logging.info("inserting data in snowflake....")
    cols = list(get_column_dict().keys())
    placeholders = placeholders = ",".join(["%s"] * len(cols))
    column_string = ",".join(cols)
    sql = f"""insert into {DB_PREFIX}raw.data_observability.looker_data_dictionary({column_string})
                values({placeholders})"""
    execute_query(query=sql, data=data, role=ROLE, warehouse=WAREHOUSE)


def slice_insert(data, slice_size=16384):
    """
    Inserts data into Snowflake, handling the 16384-row limitation.

    Parameters:
    - data: Data to be inserted into Snowflake.
    - slice_size (int, optional): Size of each slice. Defaults to 16384.

    Note: Snowflake limits each call to 16384 rows. The function splits the data into
    slices and inserts them using `insert_snowflake`.
    """
    for chunk in slice_iterator(data, slice_size):
        insert_snowflake(chunk)


def get_all_fields_for_models(data, sdk):
    """
    Fetches field values for all explores of a given model concurrently using multithreading.

    Parameters:
    - data: An object representing the model containing explores for which field values
            need to be retrieved.
    - sdk: Looker SDK instance for making requests.

    Returns:
    - A flattened generator containing field details for all explores in the specified model.

    Note:
    The function utilizes ThreadPoolExecutor with 3 threads to concurrently retrieve
    field values for each explore within the given model using the `get_field_values` function.
    The results are then flattened into a generator for efficient processing.
    """

    with ThreadPoolExecutor(max_workers=3) as executor:
        res = executor.map(
            lambda x: get_field_values(data.name, x.name, sdk), data.explores
        )
    res_flatten = (tup for l in res for tup in l)
    return res_flatten


def execute():
    """Executes the ETL"""
    sdk = DeelLooker()._authenticate()
    data = get_all_models_and_explores()
    with ThreadPoolExecutor(max_workers=3) as executor:
        res = executor.map(lambda x: get_all_fields_for_models(x, sdk), data)
    flatten_res = (row for ls in res for row in ls)
    prepare_table()
    slice_insert(flatten_res)


if __name__ == "__main__":
    execute()
