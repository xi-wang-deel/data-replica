from utils import get_pr_files
from snowflake_utils import snowflake_connection
from secrets import (
    PR_NUMBER,
    PROD_DBS
)


def clone_db_for_pull_request():
    """
    Clone the production databases to use for the PR
    """
    con = snowflake_connection()
    prefix = f'PR{PR_NUMBER}_'
    base_qry = """
    create or replace database {prefix}{db} clone {db};
    
    grant ownership on database {prefix}{db} to role cloner;
    grant ownership on all tables in database {prefix}{db} to role cloner revoke current grants;
    grant ownership on all views in database {prefix}{db} to role cloner revoke current grants;
    grant ownership on all schemas in database {prefix}{db} to role cloner revoke current grants;
    grant ownership on all functions in database {prefix}{db} to role cloner revoke current grants;
    """

    for db in PROD_DBS:
        for query in base_qry.split(';'):
            con.cursor().execute(
                query.format(
                    prefix=prefix,
                    db=db,
                )
            )

    # Grant permissions to the looker user role
    base_qry = """
    grant usage on database {prefix}analytics to reporter;

    grant usage on all schemas in database {prefix}analytics to role reporter;
    grant select on all tables in database {prefix}analytics to role reporter;
    grant select on all views in database {prefix}analytics to role reporter;

    grant usage on future schemas in database {prefix}analytics to role reporter;
    grant select on future tables in database {prefix}analytics to role reporter;
    grant select on future views in database {prefix}analytics to role reporter;
    """

    for query in base_qry.split(';'):
        con.cursor().execute(
            query.format(
                prefix=prefix,
            )
        )

    con.close()
    return

if __name__ == '__main__':
    if get_pr_files(['dbt']):
        clone_db_for_pull_request()
    
    