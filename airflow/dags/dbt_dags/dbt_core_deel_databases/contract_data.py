import os
import json
from typing import List, Tuple
from collections import namedtuple
from dateutil.parser import parse

from deel_custom_packages.utils.snowflake_utils import snowflake_connection


def run_sql(sql: str) -> list:
    con = snowflake_connection()
    cur = con.cursor()
    try:
        [cur.execute(s) for s in sql.split(";")]
        header = [col[0].lower() for col in cur.description]
        rows = cur.fetchall()
    finally:
        con.close()

    Contract = namedtuple("Contract", header)
    rows = [Contract(*[val for val in row]) for row in rows]

    return rows


def compare_json(current: dict, old: dict, path: str = None) -> Tuple[dict, dict]:
    new, updated = [], []
    old = old or {}

    for key, val in current.items():
        path = ".".join([path, key]) if path else key

        if key not in old:
            if val is not None:
                new.append(path)

        elif different(val, old.get(key)):
            if old.get(key) is None:
                new.append(path)
            elif type(val) == dict:
                new, updated = compare_json(val, old.get(key), path)
            else:
                updated.append(path)

    return new, updated


def different(a, b) -> bool:
    # Check if the dates are the same but the formats might differ
    # E.g: 2020-01-01T00:00:00Z and 2020-01-01T00:00:00.000Z
    try:
        return parse(a) != parse(b)
    except:  # noqa: E722
        return a != b


def insert_rows(rows: List[tuple]) -> list:
    raw_db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
    con = snowflake_connection()
    query = f"""
        insert into {raw_db}.public.contract_changes (contract_id, new_fields, updated_fields, changed_at)
        select $1, split($2, '|'), split($3, '|'), $4
        from values (%s, %s, %s, %s)
    """
    try:
        con.cursor().executemany(query, rows)
    finally:
        con.close()
    return


def insert_contract_data_changes():
    raw_db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
    query = f"""
        set max_date = (select ifnull(max(changed_at), '2000-01-01') from {raw_db}.public.contract_changes);

        with scd as (
            select
                s.contract_id,
                s.dbt_valid_from,
                s.data,
                lag(s.data) over (partition by s.contract_id order by s.dbt_valid_from) as data_lag
            from
                transformation.deel_public.contract_snapshot s
            where
                s.data is not null
                and exists (select 1 from transformation.deel_public.contract_snapshot i
                where dbt_valid_from > $max_date and i.contract_id = s.contract_id)
            qualify
                data_lag is not null
                and row_number() over (partition by s.contract_id, s.data order by s.dbt_valid_from) = 1
        )

        select *
        from scd s
        where not exists (select 1 from {raw_db}.public.contract_changes t where s.contract_id = t.contract_id
        and s.dbt_valid_from = t.changed_at)
    """

    rows = run_sql(query)
    if not rows:
        return "No new records to process"

    insert = []
    for row in rows:
        data = json.loads(row.data)
        data_lag = json.loads(row.data_lag)

        new, updated = compare_json(data, data_lag)

        insert.append(
            [
                row.contract_id,
                "|".join(new) or None,
                "|".join(updated) or None,
                str(row.dbt_valid_from),
            ]
        )

    if insert:
        for i in range(0, len(insert), 16300):
            insert_rows(insert[i: i + 16300])

    return "Inserted {} records into {}.public.contract_changes".format(
        len(insert), raw_db
    )
