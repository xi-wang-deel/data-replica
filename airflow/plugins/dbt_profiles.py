import os
from airflow.plugins_manager import AirflowPlugin

class DBTProfiles(AirflowPlugin):
  path = "/usr/local/airflow/.dbt"
  filename = "profiles.yml"
  yml_code = """
  dbt_test:
    target: dev
    outputs:
      dev:
        type: snowflake
        account: dd28057.eu-west-1
        # User/password auth
        user: piotrrosiak
        password: JUEYYPumudqBV4r
        role: ACCOUNTADMIN
        database: DEMO_DB
        warehouse: COMPUTE_WH
        schema: public
        threads: 2
        client_session_keep_alive: False
        query_tag: dbt_leo_test
  """

  if not os.path.exists(path):
      os.makedirs(path)

  with open(os.path.join(path, filename), 'w') as f:
      f.write(yml_code)
