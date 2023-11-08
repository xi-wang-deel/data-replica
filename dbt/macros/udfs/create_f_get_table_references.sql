{% macro create_f_get_table_references() %}
create or replace function get_table_references(input_dict object)
returns array
language python
runtime_version = '3.10'
handler = 'get_table_references'
as

$$
import re

def get_table_references(input_dict):
    sql = input_dict.get('query_text', '')  # Retrieve the query_text from the input dictionary
    query_id = input_dict.get('query_id', '')
    user_name = input_dict.get('user_name', '')
    start_time = input_dict.get('start_time', '')

    table_references = []
    filter_strings = ['RAW', 'ANALYTICS', 'TRANSFORMATION']

    # Extract refs after FROM
    from_match = re.search(r"FROM ([\w.]+)", sql, re.IGNORECASE)
    if from_match:
        table_name = from_match.group(1)
        table_references.append({
            'table_name': table_name,
            'query_id': query_id,
            'user_name': user_name,
            'start_time': start_time
        })

    # Extract refs after JOINS
    join_matches = re.finditer(r"(?:LEFT|RIGHT|INNER)?\s*JOIN ([\w.]+)", sql, re.IGNORECASE)
    for match in join_matches:
        table_name = match.group(1)
        table_references.append({
            'table_name': table_name,
            'query_id': query_id,
            'user_name': user_name,
            'start_time': start_time
        })

    # Filter results to just raw, transformation, analytics databases
    filtered_table_references = [ref for ref in table_references if any(ref['table_name'].startswith(prefix) for prefix in filter_strings)]

    return filtered_table_references
$$


{% endmacro %}
