"""
A maintenance workflow that you can deploy into Airflow to periodically clean
out the DagRun, TaskInstance, Log, XCom, Job DB and SlaMiss entries to avoid
having too much data in your Airflow MetaStore.
airflow trigger_dag --conf '[curly-braces]"maxDBEntryAgeInDays":30[curly-braces]' airflow-db-cleanup
--conf options:
    maxDBEntryAgeInDays:<INT> - Optional
"""
from airflow import DAG, settings
from airflow.configuration import conf
from airflow.operators.python import PythonOperator
from airflow.utils.dates import days_ago
from airflow.utils.task_group import TaskGroup
# from airflow.jobs.base_job import BaseJob
from airflow.models import (
    DagBag,
    DagModel,
    DagRun,
    ImportError,
    Log,
    SlaMiss,
    RenderedTaskInstanceFields,
    TaskInstance,
    TaskReschedule,
    Variable,
    Trigger,
    XCom,
)
from airflow.operators.dummy import DummyOperator
from croniter import croniter
from dag_owners.owners import get_owner
from datetime import datetime, timedelta, time
import dateutil.parser
from deel_custom_packages.utils.aws_utils import S3Interface, prep_copy_file
from deel_custom_packages.utils.airflow_utils import write_dict_csv
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.snowflake_utils import snowflake_connection
import logging
from math import ceil
import os
from snowflake.connector.errors import ProgrammingError as programming_error
from sqlalchemy.exc import ProgrammingError
from sqlalchemy.orm import load_only

try:
    # airflow.utils.timezone is available from v1.10 onwards
    from airflow.utils import timezone

    now = timezone.utcnow
except ImportError:
    now = datetime.utcnow


DEFAULT_MAX_DB_ENTRY_AGE_IN_DAYS = float(
    Variable.get("airflow_db_cleanup__max_db_entry_age_in_days", 14)
)
# Prints the database entries which will be getting deleted;
# set to False to avoid printing large lists and slowdown process
PRINT_DELETES = False
# Whether the job should delete the db entries or not. Included if you want to
# temporarily avoid deleting the db entries.
ENABLE_DELETE = True

# Defining a list of airflow objects to be cleaned
OBJECTS_TO_CLEAN = [
    # {BaseJob,BaseJob.latest_heartbeat],
    [DagModel, DagModel.last_parsed_time],
    [DagRun, DagRun.execution_date],
    [ImportError, ImportError.timestamp],
    [Log, Log.dttm],
    [SlaMiss, SlaMiss.execution_date],
    [RenderedTaskInstanceFields, RenderedTaskInstanceFields.execution_date],
    [TaskInstance, TaskInstance.execution_date],
    [TaskReschedule, TaskReschedule.execution_date],
    [Trigger, Trigger.created_date],
    [XCom, XCom.execution_date],
]
try:
    from airflow.models import TaskFail

    OBJECTS_TO_CLEAN.append([[TaskFail, TaskFail.execution_date]])

except Exception as e:
    logging.error(e)

# Check for celery executor
airflow_executor = str(conf.get("core", "executor"))
logging.info("Airflow Executor: " + str(airflow_executor))
if airflow_executor == "CeleryExecutor":
    logging.info("Including Celery Modules")
    try:
        from celery.backends.database.models import Task, TaskSet

        OBJECTS_TO_CLEAN.extend(
            (
                [Task, Task.date_done],
                [TaskSet, TaskSet.date_done]
            )
        )

    except Exception as e:
        logging.error(e)

OBJECTS_TO_CLEAN_DICT = [
    {"airflow_db_model": db_object[0], "age_check_column": db_object[1]} for db_object in OBJECTS_TO_CLEAN
    ]

session = settings.Session()

# defining DAG defaults.
DEFAULT_ARGS = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "start_date": days_ago(1),
    "retries": 1,
    "on_failure_callback": slack.send_dag_failure_alert,
    "retry_delay": timedelta(minutes=1),
}

dag = DAG(
    dag_id=os.path.basename(__file__).replace(".py", ""),
    default_args=DEFAULT_ARGS,
    start_date=days_ago(1),
    schedule_interval='@daily',
    tags=["maintenance", "airflow", "db"],
    max_active_runs=1,
)
if hasattr(dag, "doc_md"):
    dag.doc_md = __doc__
if hasattr(dag, "catchup"):
    dag.catchup = False


def print_configuration_function(**context):
    logging.info("Loading Configurations...")

    dag_run_conf = context.get("dag_run").conf
    logging.info("dag_run.conf: " + str(dag_run_conf))

    max_db_entry_age_in_days = None
    if dag_run_conf:
        max_db_entry_age_in_days = dag_run_conf.get("maxDBEntryAgeInDays", None)
    logging.info("maxDBEntryAgeInDays from dag_run.conf: " + str(dag_run_conf))
    if max_db_entry_age_in_days is None or max_db_entry_age_in_days < 1:
        logging.info(
            "maxDBEntryAgeInDays conf variable isn't included or Variable "
            + "value is less than 1. Using Default '"
            + str(DEFAULT_MAX_DB_ENTRY_AGE_IN_DAYS)
            + "'"
        )
        max_db_entry_age_in_days = DEFAULT_MAX_DB_ENTRY_AGE_IN_DAYS
    max_date = now() + timedelta(-max_db_entry_age_in_days)
    logging.info("Finished Loading Configurations")
    logging.info("")

    logging.info("Configurations:")
    logging.info("max_db_entry_age_in_days: " + str(max_db_entry_age_in_days))
    logging.info("max_date:                 " + str(max_date))
    logging.info("enable_delete:            " + str(ENABLE_DELETE))
    logging.info("session:                  " + str(session))
    logging.info("")

    logging.info("Setting max_execution_date to XCom for Downstream Processes")
    context["ti"].xcom_push(key="max_date", value=max_date.isoformat())


print_configuration = PythonOperator(
    task_id="print_configuration",
    python_callable=print_configuration_function,
    provide_context=True,
    dag=dag,
)


def frequency_in_days(cron_schedule):
    """
    Calculate the number of days between two successive occurrences of a cron schedule.

    Args:
        cron_schedule (str): The cron schedule string.

    Returns:
        int: The number of days between two successive occurrences of the cron schedule.
    """
    if cron_schedule is None:
        return None
    start_date = datetime.combine(datetime.today(), time.min)

    cron_1 = croniter(cron_schedule, start_date)
    next_schedule_1 = cron_1.get_next(datetime)
    cron_2 = croniter(cron_schedule, next_schedule_1)
    next_schedule_2 = cron_2.get_next(datetime)
    # using next_schedule_1 and next_schedule_2 to calculate the maximum days possible between scheduled runs
    days_difference = (next_schedule_2 - next_schedule_1).days

    return days_difference


def dagrun_maxdate() -> dict:
    """
    get the time between two Dag run schedules in days, then multiply the DEFAULT_MAX_DB_ENTRY_AGE_IN_DAYS
    variable, and use this to calculate the oldest date for each dagrun such that the will be at least
    DEFAULT_MAX_DB_ENTRY_AGE_IN_DAYS number of dagruns after this date. If a dag has catchup = True, get the start date
    and delete dagruns older than this day.
    """
    dag_bag = DagBag()

    if not dag_bag.import_errors:
        oldest_dagrun_date = {}
        for dag_id, dag in dag_bag.dags.items():
            schedule_interval = dag.schedule_interval if dag.schedule_interval else None
            max_date = days_ago(DEFAULT_MAX_DB_ENTRY_AGE_IN_DAYS * (frequency_in_days(schedule_interval) or 0 + 1))
            oldest_dagrun_date[dag_id] = max_date
            catchup = dag.catchup if dag.catchup else False
            start_date = dag.start_date if dag.start_date else max_date
            if catchup:
                oldest_dagrun_date[dag_id] = start_date

        return oldest_dagrun_date
    else:
        # Handle import errors, if any
        print(f"Error loading DAGs: {dag_bag.import_errors}")
        return None


def cleanup_db_fn(**db_object):
    """"function to clean the airflow DB"""
    airflow_db_model = db_object["params"].get("airflow_db_model")
    age_check_column = db_object["params"].get("age_check_column")

    session = settings.Session()
    print("session: ", str(session))

    keep_objects = {"DagRun": DagRun, "Log": Log}
    if airflow_db_model.__name__ in keep_objects.keys():
        logging.info(f"working on {airflow_db_model.__name__}")
        for dag_id, max_date in dagrun_maxdate().items():
            query = session.query(airflow_db_model).filter(
                keep_objects[airflow_db_model.__name__].dag_id == dag_id, age_check_column < max_date
            )

            result = query.all()
            if result:
                logging.info(
                    f"Deleting {airflow_db_model.__name__} for dag {dag_id} older than {max_date.strftime('%Y-%m-%d')}"
                )
                query.delete(synchronize_session=False)

                session.commit()

            return "OK"

    else:
        oldest_date = days_ago(
            int(Variable.get("max_metadb_storage_days", default_var=DEFAULT_MAX_DB_ENTRY_AGE_IN_DAYS))
        )
        print("oldest_date: ", oldest_date)

        query = session.query(airflow_db_model).filter(age_check_column <= oldest_date)
        print(str(airflow_db_model), ": ", str(query.all()))
        query.delete(synchronize_session=False)

        session.commit()

        return "OK"


def store_csv_on_s3(
    log_rows: list,
    file_name: str,
    table_name: str,
    schema: str,
    archive_folder: str = None,
    do_truncate: bool = True,
    archive: bool = True,
):
    """store csv rows on s3"""
    # stage data in s3
    logging.info("Storing on S3!! table:" + table_name)
    s3 = S3Interface()
    headers = list(log_rows[0].keys())
    logs = {"headers": headers, "rows": log_rows}
    files = [write_dict_csv(file_name, logs)]
    copy_query = prep_copy_file(
        s3,
        files,
        archive_folder,
        archive,
        do_truncate,
    )
    return copy_query


def paginate_results(query, num_rows, table_name, schema="airflow", batch_size=500000):
    """Paginates results if there are a lot of rows"""
    file_names = []
    part_num = 1
    archive = False
    for i in range(0, num_rows, batch_size):
        res = query.slice(start=i, stop=i + batch_size)
        if ceil(num_rows / batch_size) > 1:
            file_name = f"{table_name}_{part_num}.csv"
        else:
            file_name = f"{table_name}.csv"
            archive = True
        logging.info(res)
        log_rows = [
            {
                "id": log.id,
                "dttm": log.dttm,
                "dag_id": log.dag_id,
                "task_id": log.task_id,
                "event": log.event,
                "execution_date": log.execution_date,
                "owner": log.owner,
                "extra": log.extra,
            }
            for log in res
        ]
        logging.info("Table: " + table_name)
        copy_query = store_csv_on_s3(
            log_rows=log_rows,
            file_name=file_name,
            table_name=table_name,
            schema=schema,
            archive_folder=None,
            do_truncate=False,
            archive=archive,
        )
        if copy_query:
            logging.info("Successfully Stored file: " + file_name)
            file_names.append(file_name)
        else:
            logging.info("Failed to Store File: " + file_name)
        part_num += 1
    logging.info("QUERY LIST:" + str(file_names[:10]))
    return file_names


# Need to backup audit logs.
def extract_audit_logs(**context):
    try:
        logging.info("Extracting audit logs data...")
        airflow_db_model = context["params"].get("airflow_db_model")
        age_check_column = context["params"].get("age_check_column")
        max_date = context["ti"].xcom_pull(
            task_ids=print_configuration.task_id, key="max_date"
        )
        max_date = dateutil.parser.parse(max_date)  # stored as iso8601 str in xcom
        logging.info("Age Check Column: " + str(age_check_column))
        logging.info("Extracting rows before: " + str(max_date))

        query = session.query(airflow_db_model).options(load_only(age_check_column))
        query = query.filter(
            age_check_column <= max_date,
        ).order_by(Log.id)

        num_rows = query.count()
        logging.info("Number of rows to backup: " + str(num_rows))
        if num_rows > 0:
            logging.info("PAGINATING RESULTS")
            file_names = paginate_results(
                query=query,
                num_rows=num_rows,
                table_name="audit_logs_delta",
                schema="airflow",
                batch_size=250000,
            )
        else:
            logging.info("Nothing to backup.")
            file_names = []
        context["ti"].xcom_push(key="file_names", value=file_names)
    except ProgrammingError as err:
        logging.error(err)
        logging.error("Error while fetching Audit Log rows.")
        raise err
    finally:
        return


def cleanup_s3(file_name, file_list, archive_folder, unload_query):
    """
    archives file and cleans the s3 stage folder by consolidating part files into 1
    """
    # first archive existing file.
    # TODO: Write a function to move the file to the archive folder. the current one needs a file to upload.
    #

    s3 = S3Interface()
    # file_path = os.path.join("/tmp", file_name)
    # logging.info("archiving file " + file_name)
    # s3.archive(
    #     file_path=file_path, s3_folder=archive_folder, file_type="csv", replace=True
    # )

    # remove split files
    s3_keys = [f"staging/{file}" for file in file_list]
    s3.remove_files(s3_keys)

    # now dump the whole delta table into s3
    try:
        statements = unload_query.split(";")
        with snowflake_connection() as con:
            cursor = con.cursor()
            for statement in statements:
                cursor.execute(statement)
    except programming_error as err:
        logging.error(err.msg)
        logging.error("Could Not Unload data to S3. ")


def load_audit_logs_to_snowflake(**context):
    """
    Loads delta table from csv, then inserts only missing new rows into
    RAW.airflow.audit_logs
    """
    logging.info("LOADING TO SNOWFLAKE STARTED!!")
    file_list = context["ti"].xcom_pull(
        task_ids=extract_audit_logs_task.task_id, key="file_names"
    )
    if not file_list:
        logging.info("Nothing to Load!")
        return
    raw_db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
    target_table = f"{raw_db}.AIRFLOW.audit_logs"
    delta_table = f"{raw_db}.AIRFLOW.audit_logs_delta"
    logging.info("Target Table:" + target_table)
    logging.info("Delta table" + delta_table)

    copy_query = """
        copy into {delta_table}("ID","DTTM","DAG_ID","TASK_ID","EVENT","EXECUTION_DATE","OWNER","EXTRA")
        from @s3_stage/{file_name}
        file_format = (format_name = csv_format skip_header = 1
            FIELD_OPTIONALLY_ENCLOSED_BY = '"' NULL_IF = ('\\N', 'NULL', 'NUL', ''));
    """
    create_table = """CREATE TABLE IF NOT EXISTS {}
                            (id integer,
                              dttm datetime,
                              dag_id varchar,
                              task_id varchar,
                              event varchar,
                              execution_date datetime,
                              owner varchar,
                              extra varchar
                          );
                        """
    merge_query = f"""insert into {target_table}
                        SELECT
                            to_char(delta.dttm, 'YYYYMMDD')::int || delta.id as id,
                            delta.dttm,
                            delta.dag_id,
                            delta.task_id,
                            delta.event,
                            delta.execution_date,
                            delta.owner,
                            delta.extra
                        FROM raw.airflow.audit_logs_delta as delta
                        LEFT JOIN raw.airflow.audit_logs as trg
                            ON trg.id = to_char(delta.dttm, 'YYYYMMDD')::int || delta.id
                        WHERE trg.id is null
                        """
    with snowflake_connection() as con:
        cursor = con.cursor()
        cursor.execute(create_table.format(delta_table))
        cursor.execute(create_table.format(target_table))
        cursor.execute(f"use schema {raw_db}.api;")
        cursor.execute(f"truncate table {delta_table};")
        for file in file_list:
            copy_into = copy_query.format(delta_table=delta_table, file_name=file)
            logging.info(file)
            res = cursor.execute(copy_into)
            logging.info("RESULT: " + str(res.fetchall()))
        res = cursor.execute(merge_query)
        logging.info("RESULT: " + str(res.fetchall()))

    if len(file_list) > 1:
        unload_query = f"""
                use schema {raw_db}.api;
                copy into @s3_stage
                from {delta_table}
                overwrite = true
                file_format = csv_format
                """
        cleanup_s3(
            file_name=delta_table.split(".")[2] + ".csv",
            file_list=file_list,
            archive_folder=target_table.split(".")[2],
            unload_query=unload_query,
        )
    return


start_task = DummyOperator(task_id='start_task', dag=dag)

end_task = DummyOperator(task_id='end_task', dag=dag)

with TaskGroup(group_id="clean_db_objects", dag=dag) as clean_db_objects_group:
    for db_object in OBJECTS_TO_CLEAN_DICT:
        cleanup_op = PythonOperator(
            task_id="cleanup_" + str(db_object["airflow_db_model"].__name__),
            python_callable=cleanup_db_fn,
            params=db_object,
            provide_context=True,
            dag=dag,
        )
        if db_object["airflow_db_model"].__name__ == "Log":
            with TaskGroup(group_id="backup_logs", dag=dag) as backup_logs_group:
                extract_audit_logs_task = PythonOperator(
                    task_id="extract_audit_logs",
                    python_callable=extract_audit_logs,
                    params=db_object,
                    provide_context=True,
                    dag=dag,
                )

                load_audit_logs_to_snowflake_task = PythonOperator(
                    task_id="load_audit_logs",
                    python_callable=load_audit_logs_to_snowflake,
                    params=db_object,
                    provide_context=True,
                    dag=dag,
                )
                extract_audit_logs_task >> load_audit_logs_to_snowflake_task >> cleanup_op


start_task >> print_configuration >> clean_db_objects_group >> end_task
