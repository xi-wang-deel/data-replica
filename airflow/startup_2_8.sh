#!/bin/sh
# only to be used to test Airflow 2.8. To be deleted. 

echo "Running startup script to install libraries";
sudo pip install airflow-provider-fivetran-async==2.0.0 looker-sdk==23.20.1 paramiko==3.4.0 dbt-core==1.6.0 dbt-snowflake==1.6.0 snowflake-connector-python==3.6.0 "snowflake-connector-python[pandas]==3.6.0" ||\
pip3 install airflow-provider-fivetran-async==2.0.0 looker-sdk==23.20.1 paramiko==3.4.0 dbt-core==1.6.0 dbt-snowflake==1.6.0 snowflake-connector-python==3.6.0 "snowflake-connector-python[pandas]==3.6.0";
sudo pip install pydantic==2.5.3 networkx==3.2.1 cron-descriptor==1.4.0 PyGithub~=2.1.1 github python-dotenv==1.0.0 ||\
pip3 install pydantic==2.5.3 networkx==3.2.1 cron-descriptor==1.4.0 PyGithub~=2.1.1 github python-dotenv==1.0.0;
