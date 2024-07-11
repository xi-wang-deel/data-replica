# About aws-mwaa-local-runner

This repository provides a command line interface (CLI) utility that replicates an Amazon Managed Workflows for Apache Airflow (MWAA) environment locally.

This image was customised for our use case at Deel and cloned originally from: https://github.com/aws/aws-mwaa-local-runner/tree/v2.6.3

## About the CLI

The CLI builds a Docker container image locally that’s similar to a MWAA production image. This allows you to run a local Apache Airflow environment to develop and test DAGs, custom plugins, and dependencies before deploying to MWAA.

## Preliquisites 

We use colima in place for docker desktop. To install colima
- if installed, move docker desktop to bin to unistall both docker desktop and docker CLI.
- install colima 
```bash
brew install colima 
```
- install docker 
```bash
brew install docker 
```
- install docker-compose
```bash
brew install docker-compose 
```
- start colima. Run the command below to start colima with the specified architecture, vm type, compute, and ram units. 
```bash
colima start --arch aarch64 --vm-type=vz --vz-rosetta --cpu 4 --memory 6
```
- ensure dbt profile file existing in ```~/.dbt/profiles.yml```
- ensure snowflake key in ```~/rsa_snowflake_key.p8```. See [guide](https://docs.snowflake.com/en/user-guide/key-pair-auth) on how to generate one and add to your user. (Only users with the SECURITYADMIN role or higher can alter a user.)

## Get started

```bash
cd aws-mwaa-local-runner;
./mwaa-local-env --help
```

### Step zero: Setup AWS SSO
Go to AWS SSO on https://deel-sso.awsapps.com/start/ and click ```DEV``` account.
Choose ```Data``` role from options and click on ```Access Keys``` 
Copy These 3 values and copy into file ```aws-mwaa-local-runner/docker/config/.env.localrunner```
```bash
AWS_ACCESS_KEY_ID=???
AWS_SECRET_ACCESS_KEY=???
AWS_SESSION_TOKEN=???
```
After this Restart the airflow with 
```bash
./mwaa-local-env start
```
It will recreate the container again and refresh the access keys.
Usually token expires within 12-24 hours.

### Step one: profile_docker file 
create ```~/.dbt/profiles_docker.yml``` with the following contents. Replace the placeholders with your info.
```
snowflake:
  target: transformation
  outputs:
    transformation:
      &snowflake-common
      type: snowflake
      account: dd28057.eu-west-1
      user: <EMAIL>
      role: DEVELOPER
      private_key_path: /usr/local/deel_user_files/rsa_snowflake_key.p8
      private_key_passphrase: <PASSPHRASE>
      database: DEV_TRANSFORMATION
      warehouse: DEV
      schema: dbt
      threads: 3
      client_session_keep_alive: False
      query_tag: dbt_<YOUR_NAME>

    analytics:
      <<: *snowflake-common
      database: DEV_ANALYTICS
```

### Step two: Building the Docker image

Build the Docker container image using the following command:

```bash
./mwaa-local-env build-image
```

**Note**: it takes several minutes to build the Docker image locally. Ensure you are not connected to the VPN, otherwise you will encounter download issues. 

### Step three: Running Apache Airflow

#### Local runner

Runs a local Apache Airflow environment that is a close representation of MWAA by configuration.

```bash
./mwaa-local-env start
```
### Note
if you encounter this error while starting the container
```
error getting credentials - err: exec: "docker-credential-desktop": executable file not found in $PATH, out: ```
```
delete the docker configuration file by running the command below from your root folder. See [issue]() for more info. 
```bash
rm ~/.docker/config.json
``````
To stop the local environment, Ctrl+C on the terminal and wait till the local runner and the postgres containers are stopped.

### Step four: Importing Deel's Variables and connections 
#### Setup Deel's Airflow variables and connections

```bash
./mwaa-local-env import-vars
```

On the first time you execute the above command, a new folder containing 2 Json files will be created under `aws-mwaa-local-runner/deel-airflow`.
Copy the below JSONs and paste on the corresponding file. Replace any placeholders with your info. (This only needs to be done on the first time you run).

##### airflow_variables.json
```json 
{
    "dags_home": "/usr/local/airflow/dags/",
    "dbt_home": "/usr/local/airflow/dbt/",
    "delete_dups_query": "",
    "delete_dups_zendesk_metrics_events": "",
    "is_prod": false,
    "s3_bucket": "deel-data-dev",
    "s3_dbt_folder": "dbt_docs_dev",
    "sandbox_env_config": {
        "databases": [
            "TRANSFORMATION",
            "ANALYTICS",
            "OUTBOUND_INTEGRATIONS"
        ],
        "prefixes": [
            ""
        ]
    },
    "snowflake_dev_dbs": "transformation,analytics",
    "speedcurve_urls": 3972352,
    "sql_home": "/usr/local/airflow/sql/"
}
```

##### airflow_connections.json
```json
{
  "s3_conn": {
    "conn_type": "s3",
    "description": "",
    "host": "",
    "login": "",
    "password": null,
    "schema": "",
    "port": null,
    "extra": {
          "aws_access_key_id": "", 
          "aws_secret_access_key": ""
        }
  },
  "slack_conn": {
    "conn_type": "http",
    "description": "https://hooks.slack.com/services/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",
    "host": "https://hooks.slack.com/services",
    "login": "",
    "password": null,
    "schema": "",
    "port": null,
    "extra": ""
  },
  "slack_gp-smoke-tests": {
    "conn_type": "http",
    "description": "https://hooks.slack.com/services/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",
    "host": "https://hooks.slack.com/services",
    "login": "",
    "password": null,
    "schema": "",
    "port": null,
    "extra": ""
  },
  "snowflake_conn": {
    "conn_type": "snowflake",
    "description": "",
    "host": "dd28057.eu-west-1.snowflakecomputing.com",
    "login": "<EMAIL>",
    "password": "<PASSPHRASE>",
    "schema": "API",
    "port": null,
    "extra": {
      "extra__snowflake__account": "dd28057", 
      "extra__snowflake__database": "DEV_RAW", 
      "extra__snowflake__insecure_mode": false, 
      "extra__snowflake__private_key_content": "", 
      "extra__snowflake__private_key_file": "/usr/local/deel_user_files/rsa_snowflake_key.p8", 
      "extra__snowflake__region": "eu-west-1", 
      "extra__snowflake__role": "DEVELOPER", 
      "extra__snowflake__warehouse": "DEV", 
      "private_key": "/usr/local/deel_user_files/rsa_snowflake_key.p8", 
      "passphrase": "<PASSPHRASE>", 
      "account": "dd28057", 
      "region": "eu-west-1", 
      "user": "<email>", 
      "password": "<PASSPHRASE>"
    }
  },
  "snowflake_load_conn": {
    "conn_type": "snowflake",
    "description": "",
    "host": "dd28057.eu-west-1.snowflakecomputing.com",
    "login": "<EMAIL>",
    "password": "<PASSPHRASE>",
    "schema": "API",
    "port": null,
    "extra": {
      "extra__snowflake__account": "dd28057", 
      "extra__snowflake__database": "DEV_RAW",
      "extra__snowflake__insecure_mode": false,
      "extra__snowflake__private_key_content": "",
      "extra__snowflake__private_key_file": "/usr/local/deel_user_files/rsa_snowflake_key.p8",
      "extra__snowflake__region": "eu-west-1",
      "extra__snowflake__role": "DEVELOPER",
      "extra__snowflake__warehouse": "",
      "private_key": "/usr/local/deel_user_files/rsa_snowflake_key.p8",
      "passphrase": "<PASSPHRASE>",
      "account": "dd28057",
      "region": "eu-west-1",
      "user": "<EMAIL>",
      "password": "<PASSPHRASE>"}
  }
}
```

After filling the placeholders on the connections, run:

```bash
./mwaa-local-env import-vars && ./mwaa-local-env start
```

### Step five: Accessing the Airflow UI

By default, the `bootstrap.sh` script creates a username and password for your local Airflow environment.

- Username: `admin`
- Password: `test`

#### Airflow UI

- Open the Apache Airlfow UI: <http://localhost:8080/>.


### Notes
#### DB reset
Whenever you re-build the image or get airflow database issues, it's advised to reset the db:

```bash
./mwaa-local-env reset-db
```

Then import the Variables and Connections once again:
```bash
./mwaa-local-env import-vars && ./mwaa-local-env import-connections
```
#### Secrets
We use AWS Secrets to store configuration variables and sensitive information. We currently cannot access them in local development. To enable authentication, create a `.env` file in the root (data) folder and add the variables there with the same key as in AWS Secrets, then use the `aws_secrets` function from `airflow/dags/deel_custom_packages/utils/aws_utils.py` to retrieve them. While running locally, your application will get secrets from the `.env` file, and from AWS secrets when running in production. 

## FAQs

The following section contains common questions and answers you may encounter when using your Docker container image.

### Fernet Key InvalidToken

A Fernet Key is generated during image build (`./mwaa-local-env build-image`) and is durable throughout all
containers started from that image. This key is used to [encrypt connection passwords in the Airflow DB](https://airflow.apache.org/docs/apache-airflow/stable/security/secrets/fernet.html).
If changes are made to the image and it is rebuilt, you may get a new key that will not match the key used when
the Airflow DB was initialized, in this case you will need to reset the DB (`./mwaa-local-env reset-db`).


## License

This library is licensed under the MIT-0 License. See the LICENSE file.
