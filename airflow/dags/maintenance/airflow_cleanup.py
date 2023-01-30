"""
A maintenance workflow that you can deploy into Airflow to periodically clean
out the DagRun, TaskInstance, Log, XCom, Job DB and SlaMiss entries to avoid
having too much data in your Airflow MetaStore.

airflow trigger_dag --conf '[curly-braces]"maxDBEntryAgeInDays":30[curly-braces]' airflow-db-cleanup

--conf options:
    maxDBEntryAgeInDays:<INT> - Optional

"""
import os
import airflow
from airflow import settings
from airflow.configuration import conf
from airflow.models import (
    DAG,
    DagModel,
    DagRun,
    Log,
    XCom,
    SlaMiss,
    # TaskInstance,
    Variable,
)

# try:
#     from airflow.jobs import BaseJob
# except Exception:
#     from airflow.jobs.base_job import BaseJob
from airflow.utils.task_group import TaskGroup
from airflow.operators.python_operator import PythonOperator
from datetime import datetime, timedelta
import dateutil.parser
import logging
from sqlalchemy import func, and_
from sqlalchemy.exc import ProgrammingError
from sqlalchemy.orm import load_only
from aws_utils import S3Interface, prep_copy_file
from airflow_utils import write_dict_csv
from slack_utils import slack_alert
from snowflake_utils import snowflake_connection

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

# get dag model last schedule run
try:
    dag_model_last_scheduler_run = DagModel.last_scheduler_run
except AttributeError:
    dag_model_last_scheduler_run = DagModel.last_parsed_time

# List of all the objects that will be deleted. Comment out the DB objects you
# want to skip.
DATABASE_OBJECTS = [
    # {
    #     "airflow_db_model": BaseJob,
    #     "age_check_column": BaseJob.latest_heartbeat,
    #     "keep_last": False,
    #     "keep_last_filters": None,
    #     "keep_last_group_by": None
    # },
    {
        "airflow_db_model": DagRun,
        "age_check_column": DagRun.execution_date,
        "keep_last": False,
        "keep_last_filters": [DagRun.external_trigger.is_(False)],
        "keep_last_group_by": DagRun.dag_id,
    },
    # {
    #     "airflow_db_model": TaskInstance,
    #     "age_check_column": TaskInstance.execution_date,
    #     "keep_last": False,
    #     "keep_last_filters": None,
    #     "keep_last_group_by": None
    # },
    {
        "airflow_db_model": Log,
        "age_check_column": Log.dttm,
        "keep_last": False,
        "keep_last_filters": None,
        "keep_last_group_by": None,
    },
    {
        "airflow_db_model": XCom,
        "age_check_column": XCom.execution_date,
        "keep_last": False,
        "keep_last_filters": None,
        "keep_last_group_by": None,
    },
    {
        "airflow_db_model": SlaMiss,
        "age_check_column": SlaMiss.execution_date,
        "keep_last": False,
        "keep_last_filters": None,
        "keep_last_group_by": None,
    },
    # {
    #     "airflow_db_model": DagModel,
    #     "age_check_column": dag_model_last_scheduler_run,
    #     "keep_last": False,
    #     "keep_last_filters": None,
    #     "keep_last_group_by": None
    # }
]

# Check for TaskReschedule model
# try:
#     from airflow.models import TaskReschedule
#     DATABASE_OBJECTS.append({
#         "airflow_db_model": TaskReschedule,
#         "age_check_column": TaskReschedule.execution_date,
#         "keep_last": False,
#         "keep_last_filters": None,
#         "keep_last_group_by": None
#     })

# except Exception as e:
#     logging.error(e)

# Check for TaskFail model
try:
    from airflow.models import TaskFail

    DATABASE_OBJECTS.append(
        {
            "airflow_db_model": TaskFail,
            "age_check_column": TaskFail.execution_date,
            "keep_last": False,
            "keep_last_filters": None,
            "keep_last_group_by": None,
        }
    )

except Exception as e:
    logging.error(e)

# Check for RenderedTaskInstanceFields model
# try:
#     from airflow.models import RenderedTaskInstanceFields
#     DATABASE_OBJECTS.append({
#         "airflow_db_model": RenderedTaskInstanceFields,
#         "age_check_column": RenderedTaskInstanceFields.execution_date,
#         "keep_last": False,
#         "keep_last_filters": None,
#         "keep_last_group_by": None
#     })

# except Exception as e:
#     logging.error(e)

# Check for ImportError model
try:
    from airflow.models import ImportError

    DATABASE_OBJECTS.append(
        {
            "airflow_db_model": ImportError,
            "age_check_column": ImportError.timestamp,
            "keep_last": False,
            "keep_last_filters": None,
            "keep_last_group_by": None,
        }
    )

except Exception as e:
    logging.error(e)

# Check for celery executor
airflow_executor = str(conf.get("core", "executor"))
logging.info("Airflow Executor: " + str(airflow_executor))
if airflow_executor == "CeleryExecutor":
    logging.info("Including Celery Modules")
    try:
        from celery.backends.database.models import Task, TaskSet

        DATABASE_OBJECTS.extend(
            (
                {
                    "airflow_db_model": Task,
                    "age_check_column": Task.date_done,
                    "keep_last": False,
                    "keep_last_filters": None,
                    "keep_last_group_by": None,
                },
                {
                    "airflow_db_model": TaskSet,
                    "age_check_column": TaskSet.date_done,
                    "keep_last": False,
                    "keep_last_filters": None,
                    "keep_last_group_by": None,
                },
            )
        )

    except Exception as e:
        logging.error(e)

session = settings.Session()

default_args = {
    "owner": "Leo",
    "depends_on_past": False,
    "start_date": airflow.utils.dates.days_ago(1),
    "retries": 1,
    "on_failure_callback": slack_alert,
    "retry_delay": timedelta(minutes=1),
}

dag = DAG(
    "airflow_cleanup",
    default_args=default_args,
    schedule_interval="@daily",
    start_date=airflow.utils.dates.days_ago(1),
    tags=["maintenance", "airflow", "db"],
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


def cleanup_function(**context):
    logging.info("Retrieving max_execution_date from XCom")
    max_date = context["ti"].xcom_pull(
        task_ids=print_configuration.task_id, key="max_date"
    )
    max_date = dateutil.parser.parse(max_date)  # stored as iso8601 str in xcom

    airflow_db_model = context["params"].get("airflow_db_model")
    state = context["params"].get("state")
    age_check_column = context["params"].get("age_check_column")
    keep_last = context["params"].get("keep_last")
    keep_last_filters = context["params"].get("keep_last_filters")
    keep_last_group_by = context["params"].get("keep_last_group_by")

    logging.info("Configurations:")
    logging.info("max_date:                 " + str(max_date))
    logging.info("enable_delete:            " + str(ENABLE_DELETE))
    logging.info("session:                  " + str(session))
    logging.info("airflow_db_model:         " + str(airflow_db_model))
    logging.info("state:                    " + str(state))
    logging.info("age_check_column:         " + str(age_check_column))
    logging.info("keep_last:                " + str(keep_last))
    logging.info("keep_last_filters:        " + str(keep_last_filters))
    logging.info("keep_last_group_by:       " + str(keep_last_group_by))

    logging.info("")

    logging.info("Running Cleanup Process...")

    try:
        query = session.query(airflow_db_model).options(load_only(age_check_column))

        logging.info("INITIAL QUERY : " + str(query))

        if keep_last:
            subquery = session.query(func.max(DagRun.execution_date))
            # workaround for MySQL "table specified twice" issue
            # https://github.com/teamclairvoyant/airflow-maintenance-dags/issues/41
            if keep_last_filters is not None:
                for entry in keep_last_filters:
                    subquery = subquery.filter(entry)

                logging.info("SUB QUERY [keep_last_filters]: " + str(subquery))

            if keep_last_group_by is not None:
                subquery = subquery.group_by(keep_last_group_by)
                logging.info("SUB QUERY [keep_last_group_by]: " + str(subquery))

            subquery = subquery.from_self()

            query = query.filter(
                and_(age_check_column.notin_(subquery)),
                and_(age_check_column <= max_date),
            )

        else:
            query = query.filter(
                age_check_column <= max_date,
            )

        if PRINT_DELETES:
            entries_to_delete = query.all()

            logging.info("Query: " + str(query))
            logging.info(
                "Process will be Deleting the following "
                + str(airflow_db_model.__name__)
                + "(s):"
            )
            for entry in entries_to_delete:
                logging.info(
                    "\tEntry: "
                    + str(entry)
                    + ", Date: "
                    + str(entry.__dict__[str(age_check_column).split(".")[1]])
                )

            logging.info(
                "Process will be Deleting "
                + str(len(entries_to_delete))
                + " "
                + str(airflow_db_model.__name__)
                + "(s)"
            )
        else:
            logging.warn(
                "You've opted to skip printing the db entries to be deleted. "
                "Set PRINT_DELETES to True to show entries!!!"
            )

        if ENABLE_DELETE:
            logging.info("Performing Delete...")
            # using bulk delete
            query.delete(synchronize_session=False)
            session.commit()
            logging.info("Finished Performing Delete")
        else:
            logging.warn(
                "You've opted to skip deleting the db entries. Set ENABLE_DELETE to"
                " True to delete entries!!!"
            )

        logging.info("Finished Running Cleanup Process")

    except ProgrammingError as e:
        logging.error(e)
        logging.error(
            str(airflow_db_model) + " is not present in the metadata. Skipping..."
        )


# Need to backup audit logs.
def extract_audit_logs(**context):
    try:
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
        )
        results = query.all()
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
            for log in results
        ]

        query_count = query.count()
        logging.info("Extracted " + str(query_count) + " log row(s).")
        logging.info(log_rows[:5])

        copy_query = "skip"
        if len(log_rows) > 0:
            # stage data in s3
            s3 = S3Interface()
            headers = list(log_rows[0].keys())
            logs = {"headers": headers, "rows": log_rows}
            csv_file = [write_dict_csv("audit_logs_delta.csv", logs)]
            copy_query = prep_copy_file(s3, csv_file, "audit_logs_delta")
            logging.info("Rows written to:" + csv_file[0])
            logging.info(copy_query)

        else:
            logging.info("Nothing to backup.")
        context["ti"].xcom_push(key="copy_query", value=copy_query)
        # return log_rows

    except ProgrammingError as e:
        logging.error(e)
        logging.error("Error while fetching Audit Log rows.")


def load_audit_logs_to_snowflake(**context):
    """
    Loads delta table from csv, then inserts only missing new rows into
    RAW.airflow.audit_logs
    """
    query = context["ti"].xcom_pull(
        task_ids=extract_audit_logs_task.task_id, key="copy_query"
    )
    if query == "skip":
        return

    logging.info("LOADING TO SNOWFLAKE STARTED!!")

    # nulling out any "" strings
    load_delta_query = query.replace(
        "FIELD_OPTIONALLY_ENCLOSED_BY = '\"'",
        "FIELD_OPTIONALLY_ENCLOSED_BY = '\"' NULL_IF = ('\\N', 'NULL', 'NUL', '')",
    )
    load_delta_query_list = load_delta_query.split(";")
    logging.info(load_delta_query)
    target_table = os.getenv("SNOWFLAKE_RAW_DB", "RAW") + ".AIRFLOW.audit_logs"
    delta_table = os.getenv("SNOWFLAKE_RAW_DB", "RAW") + ".AIRFLOW.audit_logs_delta"
    logging.info(target_table)
    logging.info(delta_table)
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
                      SELECT delta.*
                      FROM {delta_table} as delta
                      LEFT JOIN {target_table} as trg on trg.id = delta.id
                      WHERE trg.id is null;
                    """
    with snowflake_connection() as con:
        cursor = con.cursor()
        cursor.execute(create_table.format(delta_table))
        cursor.execute(create_table.format(target_table))

        for statement in load_delta_query_list:
            if "use schema" not in statement:
                statement = statement.replace("RAW.api", "RAW.airflow")

            cursor.execute(statement)

        res = cursor.execute(merge_query)
    logging.info("RESULT: " + str(res.fetchall()))


for db_object in DATABASE_OBJECTS:
    cleanup_op = PythonOperator(
        task_id="cleanup_" + str(db_object["airflow_db_model"].__name__),
        python_callable=cleanup_function,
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
            extract_audit_logs_task >> load_audit_logs_to_snowflake_task
        print_configuration >> backup_logs_group >> cleanup_op
    else:
        print_configuration >> cleanup_op
