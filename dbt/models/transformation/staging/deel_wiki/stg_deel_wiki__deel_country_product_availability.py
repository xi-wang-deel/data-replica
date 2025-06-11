# stg_deel_wiki__deel_country_product_availability


from bs4 import BeautifulSoup
from snowflake.snowpark.types import (
    StructType,
    StructField,
    StringType,
)
from snowflake.snowpark import functions as F
from snowflake.snowpark.dataframe import DataFrame


def get_page_html(dbt) -> str:
    """Query the stg_deel_wiki__pages model to get the HTML content of the page."""

    stg_deel_wiki_pages = dbt.ref("stg_deel_wiki__pages")
    page_html = (
        stg_deel_wiki_pages.select(F.col("PAGE_HTML_RENDER"))
        .where(F.col("PAGE_ID") == "4017")
        .collect()
    )
    if len(page_html) == 0:
        return ""

    return page_html[0]["PAGE_HTML_RENDER"]


def parse_html_table(page_html, schema, session) -> DataFrame:
    """
    Parse the HTML content and extract the table data.
    Args:
        page_html (str): The HTML content of the page.
        schema (StructType): The schema for the DataFrame.
        session: The Snowpark session object.
    Returns:
        snowpark.DataFrame: A DataFrame containing the extracted table data.
    """

    soup = BeautifulSoup(page_html, "html.parser")

    # Find the table in the "Deel Services by Country" section
    table = soup.find("table", style="border-color:hsl(0, 0%, 90%);border-style:solid;")

    if not table:
        raise ValueError(
            "No HTML content found for page ID 4017. Check if the page exists."
        )

    # Extract table rows
    rows = []
    for row in table.find_all("tr")[1:]:  # Skip the header row
        cells = row.find_all("td")
        row_data = [cell.text.strip() for cell in cells]

        if len(row_data) != len(schema.fields):
            raise ValueError(
                f"Found {len(row_data)} columns, expected {len(schema.fields)}. Table structure may have changed."
            )
        rows.append(row_data)

    df = session.create_dataframe(rows, schema=schema)
    df = df.withColumn("extracted_at", F.current_timestamp())

    df.show()

    return df


def model(dbt, session):
    dbt.config(
        materialized="table",
        schema="deel_wiki",
        tags=["python_model", "weekly"],
        packages=["beautifulsoup4"],
    )

    page_html = get_page_html(dbt)

    schema = StructType(
        [
            StructField("country", StringType()),
            StructField("country_code", StringType()),
            StructField("is_eor_available", StringType()),
            StructField("is_ic_available", StringType()),
            StructField("is_cor_available", StringType()),
            StructField("is_gp_available", StringType()),
            StructField("can_deel_make_payments_behalf_of_gp_clients", StringType()),
            StructField("is_payroll_connect_available", StringType()),
            StructField("is_deel_immigration_supported", StringType()),
            StructField("count_of_deel_entities", StringType()),
            StructField("time_when_deel_eor_will_be_available", StringType()),
        ]
    )

    if not page_html:
        raise ValueError(
            "Table not found in HTML. Check if the table structure has changed."
        )

    df = parse_html_table(page_html, schema, session)

    # Remove rows where country_code is empty
    df = df[(df["country_code"] != "-") & (df["country_code"] != "")]

    return df
