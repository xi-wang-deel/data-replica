import os
import json
import looker_sdk
import logging
from datetime import datetime
from concurrent.futures import ThreadPoolExecutor
from deel_custom_packages.utils.aws_utils import Secrets
from deel_custom_packages.utils.snowflake_utils import snowflake_connection
from looker_sdk.sdk.api40.models import WriteUserAttributeWithValue

# TODO: Refactor to segregate the different steps into tasks  read_API - Process - Store_in_DB
# TODO: Translate the Role and group Ids into their names (transformation step)
# TODO: Extract created_at field from each credential object and find the min value, that will be the user_created_date.


AIRFLOW_LOOKER_CLIENT_ID = Secrets.get_secret("AIRFLOW_LOOKER_CLIENT_ID")
AIRFLOW_LOOKER_CLIENT_SECRET = Secrets.get_secret("AIRFLOW_LOOKER_CLIENT_SECRET")

TABLE_COLUMNS = [
    ("id", "int"),
    ("first_name", "varchar"),
    ("last_name", "varchar"),
    ("email", "varchar"),
    ("is_disabled", "BOOLEAN"),
    ("last_login_date", "timestamp_ntz"),
    ("last_login_method", "varchar"),
    ("current_session_created_at", "timestamp_ntz"),
    ("current_session_expires_at", "timestamp_ntz"),
    ("current_session_login_method", "varchar"),
    ("has_api_credentials", "BOOLEAN"),
    ("presumed_looker_employee", "BOOLEAN"),
    ("verified_looker_employee", "BOOLEAN"),
    ("role_ids", "varchar"),
    ("group_ids", "varchar"),
    ("job_title", "varchar"),
    ("department", "varchar"),
    ("team", "varchar"),
    ("subteam", "varchar"),
    ("is_mgmt", "BOOLEAN"),
    ("last_updated", "timestamp_ntz"),
]

SQL_DROP_TABLE = """DROP TABLE IF EXISTS {db}.data_observability.looker_users;"""
SQL_CREATE_TABLE = """
create table {db}.data_observability.looker_users(
   {columns}
)
"""

SQL_INSERT = """insert into {db}.data_observability.looker_users (
       {columns}
        )
        values({placeholders})
"""


def initialize_looker_sdk():
    os.environ["LOOKERSDK_BASE_URL"] = r"https://deel.cloud.looker.com"
    os.environ["LOOKERSDK_VERIFY_SSL"] = "True"
    os.environ["LOOKERSDK_CLIENT_ID"] = AIRFLOW_LOOKER_CLIENT_ID
    os.environ["LOOKERSDK_CLIENT_SECRET"] = AIRFLOW_LOOKER_CLIENT_SECRET
    return looker_sdk.init40()


def get_user_attributes(params):
    """wrapper function to run in parallel with 10 threads
    params: tuple with user_id and sdk
    """
    user_id, sdk = params
    all_user_attributes = sdk.user_attribute_user_values(user_id=user_id)
    att_dict = {
        att.name: att.value if att.value != "" else None
        for att in all_user_attributes
        if att.name in ["job_title", "department", "team", "subteam", "is_mgmt"]
    }
    return {user_id: att_dict}


def get_all_users_info():
    """fetches all user's info from looker"""
    sdk = initialize_looker_sdk()
    logging.info("Fetching all users data...")
    # TODO: remove list slice for Prod release
    all_users = sdk.all_users()
    user_ids = [(user.id, sdk) for user in all_users]

    with ThreadPoolExecutor(max_workers=10) as executor:
        results = executor.map(get_user_attributes, user_ids)

    user_attr_dict = {k: v for result in results for k, v in result.items()}
    return all_users, user_attr_dict


def process_users(all_users, user_attr_dict):
    data = []
    last_updated = datetime.utcnow().strftime("%Y-%m-%d %H:%M:%S")
    logging.info("Processing users...")
    for user in all_users:
        last_login_dict = {
            "email": user.credentials_email.logged_in_at
            if user.credentials_email
            else "2000-01-01",
            "saml": user.credentials_saml.logged_in_at
            if user.credentials_saml
            else "2000-01-01",
            "ldap": user.credentials_ldap.logged_in_at
            if user.credentials_ldap
            else "2000-01-01",
            "google": user.credentials_google.logged_in_at
            if user.credentials_google
            else "2000-01-01",
            "looker_openid": user.credentials_looker_openid.logged_in_at
            if user.credentials_looker_openid
            else "2000-01-01",
            "looker_oidc": user.credentials_oidc.logged_in_at
            if user.credentials_oidc
            else "2000-01-01",
            "embed": user.credentials_embed[0].logged_in_at
            if user.credentials_embed
            else "2000-01-01",
            # "api": user.credentials_api3.created_at if user.credentials_api3else "2000-01-01"
        }
        last_login_date, last_login_method = max(last_login_dict.values()), max(
            last_login_dict, key=last_login_dict.get
        )
        has_api_creds = (
            True
            if len(
                [
                    api.is_disabled
                    for api in user.credentials_api3
                    if not api.is_disabled
                ]
            )
            > 0
            else False
        )

        data.append(
            (
                user.id,
                user.first_name,
                user.last_name,
                user.email,
                user.is_disabled,
                last_login_date,
                last_login_method,
                user.sessions[0].created_at if user.sessions else None,
                user.sessions[0].expires_at if user.sessions else None,
                user.sessions[0].credentials_type if user.sessions else None,
                has_api_creds,
                user.presumed_looker_employee,
                user.verified_looker_employee,
                str(user.role_ids),
                str(user.group_ids),
                user_attr_dict[user.id]["job_title"],
                user_attr_dict[user.id]["department"],
                user_attr_dict[user.id]["team"],
                user_attr_dict[user.id]["subteam"],
                user_attr_dict[user.id]["is_mgmt"],
                last_updated,
            )
        )
    logging.info("User processing complete...")
    return data


def insert_into_db(data, db):
    logging.info("Inserting into the DB...")
    placeholders = ",".join(["%s"] * len(data[0]))
    columns_with_dtypes = ", ".join([f"{col} {dtype}" for col, dtype in TABLE_COLUMNS])
    columns = ", ".join([f"{col}" for col, _ in TABLE_COLUMNS])

    # print(SQL_INSERT.format(db=db, placeholders=placeholders))
    with snowflake_connection() as conn:
        cursor = conn.cursor()
        cursor.execute(SQL_DROP_TABLE.format(db=db))
        cursor.execute(SQL_CREATE_TABLE.format(db=db, columns=columns_with_dtypes))
        cursor.executemany(
            SQL_INSERT.format(db=db, columns=columns, placeholders=placeholders), data
        )


def execute_all_users_pipeline(db="DEV_RAW"):
    """
    db: DEV_RAW or RAW depending on the environment
    """
    logging.info("Pipeline execution Started...")
    all_users, user_attr_dict = get_all_users_info()
    data = process_users(all_users, user_attr_dict)
    insert_into_db(data, db)
    logging.info("Pipeline execution Completed...")


def get_users():
    with snowflake_connection() as conn:
        cursor = conn.cursor()
        cursor.execute(
            "select * from raw.data_observability.vw_looker_user_attributes_to_update;"
        )
        while True:
            rows = cursor.fetchmany(10)
            if not rows:
                break
            yield from rows


def get_attribute_ids():
    sdk = initialize_looker_sdk()
    res = sdk.all_user_attributes()
    attribute_ids_dict = {
        att.name: att.id
        for att in res
        if att.name in ["job_title", "is_mgmt", "department", "team", "subteam"]
    }
    return attribute_ids_dict


def update_user_attributes(users, attribute_ids):
    sdk = initialize_looker_sdk()

    def _update_attributes(user):
        looker_id = user[0]
        attributes = json.loads(user[1])
        for key, val in attributes.items():
            sdk.set_user_attribute_user_value(
                user_id=looker_id,
                user_attribute_id=attribute_ids[key],
                body=WriteUserAttributeWithValue(value=str(val)),
            )

    with ThreadPoolExecutor(max_workers=10) as executor:
        executor.map(_update_attributes, users)


def run_user_attributes_update():
    users = get_users()
    attribute_ids = get_attribute_ids()
    update_user_attributes(users, attribute_ids)


if __name__ == "__main__":
    execute_all_users_pipeline()
