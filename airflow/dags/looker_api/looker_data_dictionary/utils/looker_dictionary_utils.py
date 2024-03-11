import json
import itertools
from deel_custom_packages.utils.snowflake_utils import (
    snowflake_connection,
    execute_query,
)
from deel_custom_packages.utils.looker_utils import DeelLooker
import logging
from concurrent.futures import ThreadPoolExecutor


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
    fields = sdk.lookml_model_explore(
        model_name, explore_name, fields="id, name, description, fields, filter"
    )
    dim_fields = [
        (
            "Dimension",
            dim.view_label,
            dim.label_short,
            dim.type,
            dim.description,
            dim.sql,
            dim.lookml_link,
            dim.label_short,
            dim.label,
            dim.times_used,
            dim.original_view,
            dim.view,
            dim.view_label,
            # dim.fields.sql,
            dim.name,
            dim.field_group_label,
            (
                json.dumps(
                    [
                        {"value": sql_case.value, "condition": sql_case.condition}
                        for sql_case in dim.sql_case
                    ]
                )
                if dim.sql_case
                else None
            ),
            (
                json.dumps(
                    [
                        {"field": filter.field, "condition": filter.condition}
                        for filter in dim.filters
                    ]
                )
                if dim.filters
                else None
            ),
            # None,
        )
        for dim in fields.fields.dimensions
    ]
    measure_fields = [
        (
            "Measure",
            measure.view_label,
            measure.label_short,
            measure.type,
            measure.description,
            measure.sql,
            measure.lookml_link,
            measure.label_short,
            measure.label,
            measure.times_used,
            measure.original_view,
            measure.view,
            measure.view_label,
            # measure.fields.sql,
            measure.name,
            measure.field_group_label,
            (
                json.dumps(
                    [
                        {"value": sql_case.value, "condition": sql_case.condition}
                        for sql_case in measure.sql_case
                    ]
                )
                if measure.sql_case
                else None
            ),
            (
                json.dumps(
                    [
                        {"field": filter.field, "condition": filter.condition}
                        for filter in measure.filters
                    ]
                )
                if measure.filters
                else None
            ),
            # None,
        )
        for measure in fields.fields.measures
    ]
    return dim_fields + measure_fields


def insert_snowflake(data):
    """Inserts data into snowflake"""
    # TODO: We need to create a generic function for this. Also, the snowflake connection should allow us to
    #       select the role we want to use as well as the warehouse.
    print("inserting data in snowflake....")
    with snowflake_connection() as conn:
        conn.cursor().execute("use role LOADER;")
        conn.cursor().execute("use warehouse LOADING;")
        conn.cursor().executemany(
            """insert into raw.data_observability.looker_data_dictionary
               values(%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, current_timestamp())""",
            data,
        )


def slice_insert(data, slice_size=16384):
    """
    Inserts data into Snowflake, handling the 16384-row limitation.

    Parameters:
    - data: Data to be inserted into Snowflake.
    - slice_size (int, optional): Size of each slice. Defaults to 16384.

    Note: Snowflake limits each call to 16384 rows. The function splits the data into
    slices and inserts them using `insert_snowflake`.
    """
    execute_query(query="truncate table raw.data_observability.looker_data_dictionary")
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
    slice_insert(flatten_res)


if __name__ == "__main__":
    execute()
