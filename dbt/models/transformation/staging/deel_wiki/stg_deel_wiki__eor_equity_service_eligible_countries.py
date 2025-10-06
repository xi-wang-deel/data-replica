# stg_deel_wiki__eor_equity_service_eligible_countries.py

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
        .where(F.col("PAGE_ID") == "5896")
        .collect()
    )
    if len(page_html) == 0:
        return ""

    return page_html[0]["PAGE_CONTENT"]


def parse_html_table(page_html, headers, table_index) -> pd.DataFrame:
    """
    Parse the HTML content and extract the table data.
    Args:
        page_html (str): The HTML content of the page.
        headers (list): List of column headers for the table.
        table_index (int): Index of the table to extract from the HTML.
    Returns:
        pd.DataFrame: A DataFrame containing the extracted table data.
    """

    soup = BeautifulSoup(page_html, "html.parser")

    # Find the table by index
    tables = soup.findAll("table")
    if table_index >= len(tables):
        return pd.DataFrame(columns=headers)

    table = tables[table_index]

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

    # Step 1: Extract data from the HTML page
    page_html = get_page_html(dbt)

    headers = [
        "region",
        "country",
        "country_code",
        "grant_through_deel",
        "direct_grant",
    ]

    if not page_html:
        schema = StructType(
            [StructField(h, StringType()) for h in headers]
            + [StructField("extracted_at", TimestampType())]
        )
        return session.create_dataframe([], schema=schema)

    # Parse the first table
    df1 = parse_html_table(page_html, headers, table_index=3)

    # Parse the second table
    df2 = parse_html_table(page_html, headers, table_index=4)

    # Normalize column names for both DataFrames
    for df in [df1, df2]:
        df.columns = [
            col.strip().lower().replace(" ", "_").replace("-", "_")
            for col in df.columns
        ]
        df["extracted_at"] = datetime.now()

    # Combine the two DataFrames
    combined_df = pd.concat([df1, df2], ignore_index=True)

    # Define Snowflake-compatible schema
    schema = StructType(
        [
            StructField("region", StringType()),
            StructField("country", StringType()),
            StructField("country_code", StringType()),
            StructField("grant_through_deel", StringType()),
            StructField("direct_grant", StringType()),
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
    snowpark_df = session.create_dataframe(combined_df.values.tolist(), schema=schema)

    return snowpark_df
