import os
import json
import logging
from datetime import datetime
from airflow.decorators import dag, task
from dag_owners.owners import get_owner
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.snowflake_utils import snowflake_connection
from deel_custom_packages.utils.slack_utils import slack

RAW_DB = os.getenv("SNOWFLAKE_RAW_DB", "RAW")


def get_tables_info(cur):

    sql = f"""
        select t.table_catalog || '.' || t.table_schema || '."' || t.table_name || '"' as full_table_name,
           bytes /1024 /1024 as table_size_mb,
           row_count,
           table_size_mb / row_count as row_size_mb,
           ceil(table_size_mb / 16) as expected_partition_number,
           current_timestamp as run_on
        from {RAW_DB}.information_schema.tables as t
        where bytes is not null
        and row_count > 0
        and t.table_name not ilike '%fivetran%'
        order by 3 desc
    """
    res = cur.execute(
        sql,
    )
    return res


def create_table(col_list, cursor):
    sql = f"""create or replace table {RAW_DB}.data_team.table_repartition_analysis(
    """
    for col in col_list:
        sql += col[0] + " varchar,"
    sql += """total_partition_count varchar,
              total_constant_partition_count varchar,
              average_overlaps varchar,
              average_depth varchar);"""
    cursor.execute(sql)


def get_partitions(table, cursor):
    print(table)
    sql = f"select SYSTEM$CLUSTERING_INFORMATION('{table}', '(current_date)')"
    result = cursor.execute(sql)
    return json.loads(result.fetchone()[0])


default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "on_failure_callback": slack.send_dag_failure_alert,
    "start_date": datetime(2023, 4, 1),
}


@dag(
    dag_id=get_current_folder_name(),  # snowflake_table_repartitioning",
    description="Monthly table repartitioning.",
    schedule_interval="15 1 * * 1#1",
    tags=["maintenance", "snowflake", "db"],
    default_args=default_args,
    catchup=False,
)
def taskflow():
    @task
    def table_partition_analysis():
        """Analyses partitions all tables on RAW db
        and builds table raw.data_team.table_repartition_analysis
        """
        with snowflake_connection() as conn:
            cur = conn.cursor()
            tables = get_tables_info(cur)
            tables_data = tables.fetchall()
            print("creating tables")
            create_table(tables.description, cur)
            final_data = []
            for row in tables_data:
                partition_info = get_partitions(row[0], cur)
                row_cast = map(lambda x: str(x), row)
                new_row = (
                    *row_cast,
                    str(partition_info["total_partition_count"]),
                    str(partition_info["total_constant_partition_count"]),
                    str(partition_info["average_overlaps"]),
                    str(partition_info["average_depth"]),
                )
                final_data.append(new_row)
            print("inserting last step")
            res = cur.executemany(
                f"""insert into {RAW_DB}.data_team.table_repartition_analysis
                    values(%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)""",
                tuple(final_data),
            )
            print(res.rowcount)

    @task
    def repartition_tables():
        """takes all tables that have > 100 partitions
        and more than 500% than the expected partitions
        and performs an insert overwrite, causing and auto repartition.
        """
        needed_tables_sql = f"""
                select full_table_name
                     , row_count
                     , expected_partition_number
                     , total_partition_count as total_partition_count_before
                from {RAW_DB}.data_team.table_repartition_analysis
                where total_partition_count/expected_partition_number * 100 - 100 > 500
                and total_partition_count > 100
        """
        with snowflake_connection() as conn:
            cursor = conn.cursor()
            needed_tables = cursor.execute(needed_tables_sql)
            now = datetime.utcnow().strftime("%Y-%m-%d %H:%M:%S")

            for row in needed_tables.fetchall():
                new_row = [*row]
                try:
                    logging.info(f"Processing table: {row[0]}")
                    res = cursor.execute(
                        f"""insert overwrite into {row[0]}
                            select *
                            from {row[0]}"""
                    )
                    inserted = str(res.rowcount)
                except Exception as e:
                    new_row.extend([None, None, e.msg, now])
                    cursor.executemany(
                        f"""insert into {RAW_DB}.data_team.table_repartition_log
                                                     values(%s,%s,%s,%s,%s,%s,%s,%s)""",
                        [new_row],
                    )
                    logging.error(
                        f"Error while processing table {row[0]}. The table re-partitioning was skipped.\n {e.msg}"
                    )
                else:
                    partition_info = get_partitions(table=row[0], cursor=cursor)
                    new_row.extend(
                        [
                            str(partition_info["total_partition_count"]),
                            inserted,
                            None,
                            now,
                        ]
                    )
                    cursor.executemany(
                        f"""insert into {RAW_DB}.data_team.table_repartition_log
                                                                    values(%s,%s,%s,%s,%s,%s,%s,%s)""",
                        [new_row],
                    )
                    logging.info(f"{row[0]} successfully re-partitioned.")

    table_partition_analysis() >> repartition_tables()


dag = taskflow()
