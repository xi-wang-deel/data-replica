#!/bin/sh

echo "Running startup script to install libraries";
sudo pip install looker-sdk==23.20.1 paramiko==3.4.0 dbt-core==1.6.0 dbt-snowflake==1.6.0 snowflake-connector-python==3.6.0 "snowflake-connector-python[pandas]==3.6.0" ||\
pip3 install looker-sdk==23.20.1 paramiko==3.4.0 dbt-core==1.6.0 dbt-snowflake==1.6.0 snowflake-connector-python==3.6.0 "snowflake-connector-python[pandas]==3.6.0";
sudo pip install pydantic==2.5.3 networkx==3.2.1 cron-descriptor==1.4.0 lookml==3.0.3 --no-deps  PyGithub~=2.1.1 github ||\
pip3 install pydantic==2.5.3 networkx==3.2.1 cron-descriptor==1.4.0 lookml==3.0.3 --no-deps PyGithub~=2.1.1 github;
