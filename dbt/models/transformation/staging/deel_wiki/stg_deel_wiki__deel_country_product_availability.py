# stg_deel_wiki__deel_country_product_availability

import pandas as pd
from bs4 import BeautifulSoup
from datetime import datetime
from snowflake.snowpark.types import (
    StructType,
    StructField,
    StringType,
    TimestampType,
)
from snowflake.snowpark import functions as F


def get_page_html(dbt) -> str:
    """Query the stg_deel_wiki__pages model to get the HTML content of the page."""

    stg_deel_wiki_pages = dbt.ref("stg_deel_wiki__pages")
    page_html = (
        stg_deel_wiki_pages.select(F.col("PAGE_CONTENT"))
        .where(F.col("PAGE_ID") == "4017")
        .collect()
    )
    if len(page_html) == 0:
        return ""

    return page_html[0]["PAGE_CONTENT"]


def parse_html_table(page_html, headers) -> pd.DataFrame:
    """
    Parse the HTML content and extract the table data.
    Args:
        page_html (str): The HTML content of the page.
    Returns:
        pd.DataFrame: A DataFrame containing the extracted table data.
    """

    soup = BeautifulSoup(page_html, "html.parser")

    # Find the table in the "Deel Services by Country" section
    table = soup.find("table", style="border-color:hsl(0, 0%, 90%);border-style:solid;")

    if not table:
        return pd.DataFrame(columns=headers)

    # Extract table rows
    rows = []
    for row in table.find_all("tr")[1:]:  # Skip the header row
        cells = row.find_all("td")
        row_data = [cell.text.strip() for cell in cells]
        rows.append(row_data)

    df = pd.DataFrame(rows, columns=headers)

    return df


def model(dbt, session):
    dbt.config(
        materialized="table",
        schema="deel_wiki",
        tags=["python_model", "weekly"],
        packages=["beautifulsoup4"],
    )

    page_html = get_page_html(dbt)

    headers = [
        "country",
        "country_code",
        "is_eor_available",
        "is_ic_available",
        "is_cor_available",
        "is_gp_avaliable",
        "can_deel_make_payments_behalf_of_gp_clients",
        "is_payroll_connect_available",
        "is_deel_immigration_supported",
        "count_of_deel_entities",
        "time_when_deel_eor_will_be_available",
    ]

    if not page_html:
        schema = StructType(
            [StructField(h, StringType()) for h in headers]
            + [StructField("extracted_at", TimestampType())]
        )
        return session.create_dataframe([], schema=schema)

    df = parse_html_table(page_html, headers)

    # Normalize column names
    df.columns = [
        col.strip().lower().replace(" ", "_").replace("-", "_") for col in df.columns
    ]

    # Add extracted_at column and ensure it's a Python datetime
    df["extracted_at"] = datetime.now()
    df["extracted_at"] = df["extracted_at"].apply(lambda x: x.to_pydatetime())

    # Define Snowflake-compatible schema
    schema = StructType(
        [
            StructField("country", StringType()),
            StructField("country_code", StringType()),
            StructField("is_eor_available", StringType()),
            StructField("is_ic_available", StringType()),
            StructField("is_cor_available", StringType()),
            StructField("is_gp_avaliable", StringType()),
            StructField("can_deel_make_payments_behalf_of_gp_clients", StringType()),
            StructField("is_payroll_connect_available", StringType()),
            StructField("is_deel_immigration_supported", StringType()),
            StructField("count_of_deel_entities", StringType()),
            StructField("time_when_deel_eor_will_be_available", StringType()),
            StructField("extracted_at", TimestampType()),
        ]
    )
    # Remove rows where the "country" column is null or empty or country_code is empty
    df = df[
        df["country"].notnull()
        & (df["country"] != "")
        & (df["country_code"] != "-")
        & (df["country_code"] != "")
    ]

    # Create Snowpark DataFrame with explicit schema
    snowpark_df = session.create_dataframe(df.values.tolist(), schema=schema)

    return snowpark_df
