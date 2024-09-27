from bs4 import BeautifulSoup
import json
import logging
from airflow.providers.amazon.aws.hooks.s3 import S3Hook
from deel_custom_packages.utils.snowflake_utils import snowflake_connection

from airflow.models import Variable

log = logging.getLogger("airflow.task")

SOP_QUERY = """
use role TRANSFORMER;
use warehouse TRANSFORMING;
with page_tags as (
    select
        pt.page_id,
        listagg(distinct t.tag, ', ') within group (order by t.tag) as tags_list
    from transformation.stg_deel_wiki.stg_deel_wiki__page_tags as pt
        left join transformation.stg_deel_wiki.stg_deel_wiki__tags  as t
            on pt.tag_id = t.tag_id
    group by 1
)

select
    p.page_id,
    p.page_content,
    p.page_html_render,
    pt.tags_list

from

transformation.stg_deel_wiki.stg_deel_wiki__pages as p
left join page_tags as pt
        on p.page_id = pt.page_id
where
    (pt.tags_list ilike '%knowledge base, sop%' or pt.tags_list ilike '%sop kb%');
"""


def element_to_jsonl_with_text(element, page_id, element_id, parent_id):
    """
    Recursively convert HTML element to JSONL format.
    Collect all text within the tag, including its children.
    """
    jsonl_lines = []

    # Get all text content from the current element and its children
    combined_text = element.get_text(separator="\n", strip=True)

    # Create a JSON object for the current element
    element_obj = {
        "tag_id": element_id,
        "tag": element.name,
        "attributes": element.attrs,
        "parent_id": parent_id,
        "text": combined_text,
        "page_id": page_id,
    }
    jsonl_lines.append(element_obj)

    # Recursively process children elements
    count = element_id + 1
    for child in element.children:
        if child.name:  # Only process if it's a tag, not text or comment
            child_lines = element_to_jsonl_with_text(child, page_id, count, element_id)
            count += 1
            jsonl_lines.extend(child_lines)

    return jsonl_lines


def get_json_from_snowflake():
    """
    Executes a Snowflake SQL query and returns the results in the specified format.
    """
    with snowflake_connection() as con:
        cursor = con.cursor()
        cursor.execute(SOP_QUERY.split(";")[0])
        cursor.execute(SOP_QUERY.split(";")[1])
        results = cursor.execute(SOP_QUERY.split(";")[2])
        rows = results.fetchall()
        # Get column names from the cursor description
        column_names = [desc[0] for desc in results.description]
        # Create a list of dictionaries
        result_list = [dict(zip(column_names, row)) for row in rows]
        return result_list


def convert_html_to_json_with_relationship():
    """
    Converts the HTML code to a JSON structure with parent-child relationships.
    """
    target_path = "staging/wiki/"
    file_name = "wiki_sop.json"
    bucket_name = Variable.get("s3_bucket", None)

    sf_table = get_json_from_snowflake()
    element_list = []
    for row in sf_table:
        page_id = row["PAGE_ID"]
        page_content = row["PAGE_CONTENT"]
        soup = BeautifulSoup(page_content)

        # Start from the root (document) level with parent_id = None
        for element in soup:
            if element.name:
                element_list.extend(
                    element_to_jsonl_with_text(
                        element=element, page_id=page_id, element_id=1, parent_id=None
                    ),
                )
    jsonl_data = "\n".join(json.dumps(obj) for obj in element_list)
    # logging.info(jsonl_data)
    log.info(f"Uploading File: {file_name}")
    hook = S3Hook()
    hook.load_string(jsonl_data, target_path + file_name, bucket_name, True)
    return jsonl_data
