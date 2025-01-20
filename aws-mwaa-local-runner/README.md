# About aws-mwaa-local-runner

This repository provides a command line interface (CLI) utility that replicates an Amazon Managed Workflows for Apache Airflow (MWAA) environment locally.

This image was customised for our use case at Deel and cloned originally from: https://github.com/aws/aws-mwaa-local-runner/tree/v2.10.3

## About the CLI

The CLI builds a Docker container image locally that’s similar to a MWAA production image. This allows you to run a local Apache Airflow environment to develop and test DAGs, custom plugins, and dependencies before deploying to MWAA.

## Pre-requisites

We use colima in place for docker desktop. To install colima

- if installed, move docker desktop to bin to unistall both docker desktop and docker CLI.
- if you have brew installed, run `brew list`  in the terminal and run `brew uninstall <formula_name>`
- install Rancher

```bash
brew install --cask rancher
```


- install docker-compose

```bash
brew install docker-compose 
```

- start colima. Run the command below to start colima with the specified architecture, vm type, compute, and ram units.

```bash
colima start --arch aarch64 --vm-type=vz --vz-rosetta --cpu 4 --memory 6
```

- ensure dbt profile file existing in ``~/.dbt/profiles.yml``
- ensure snowflake key in ``~/rsa_snowflake_key.p8``. See [guide](https://docs.snowflake.com/en/user-guide/key-pair-auth) on how to generate one and add to your user. (Only users with the SECURITYADMIN role or higher can alter a user.)
- ensure you have a `.env` file in the root data project folder. in the file, add the following variables

```bash
EMAIL=replace_with_your_deel_email
PARAPHRASE=replace_with_paraphrase_for_snowflake_key_generated_above
SLACK_AIRFLOW_TOKEN=get_this_from_aws_secrets

# env vars for dbt -> Snowflake connection
SNOWFLAKE_ACCOUNT=dd28057.eu-west-1
SNOWFLAKE_DBT_USER=<your email>
SNOWFLAKE_DBT_USER_PRIVATE_KEY=$(cat <PATH TO YOUR SNOWFLAKE PRIVATE KEY>)
SNOWFLAKE_DBT_USER_PRIVATE_KEY_PASSPHRASE=<YOUR PRIVATE KEY PASSPHRASE>
```

## Get started

```bash
cd aws-mwaa-local-runner;
./mwaa-local-env --help
```

### Step zero: Setup AWS SSO

Go to AWS SSO on https://deel-sso.awsapps.com/start/ and click ``DEV`` account.
Choose ``Data`` role from options and click on ``Access Keys``
Copy These 3 values and copy into file ``data/.env``

```bash
AWS_ACCESS_KEY_ID=???
AWS_SECRET_ACCESS_KEY=???
AWS_SESSION_TOKEN=???
```

It will recreate the container again and refresh the access keys.
Usually token expires within 12-24 hours.

### Step one: profile_docker file

create ``~/.dbt/profiles_docker.yml`` with the following contents. Replace the placeholders "< >" with your info. If you're a member of the Data Platform Team, change the role to `PLATFORM_DEVELOPER`

```
snowflake:
  target: transformation
  outputs:
    transformation:
      &snowflake-common
      type: snowflake
      account: '{{ env_var(''SNOWFLAKE_ACCOUNT'') }}'
      user: '{{ env_var(''SNOWFLAKE_DBT_USER'') }}'
      role: DEVELOPER
      private_key: '{{ env_var(''SNOWFLAKE_DBT_USER_PRIVATE_KEY'') }}'
      private_key_passphrase: '{{ env_var(''SNOWFLAKE_DBT_USER_PRIVATE_KEY_PASSPHRASE'') }}'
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
```

To stop the local environment, Ctrl+C on the terminal and wait till the local runner and the postgres containers are stopped.

### Step four: Accessing the Airflow UI

By default, the `bootstrap.sh` script creates a username and password for your local Airflow environment.

- Username: `admin`
- Password: `test`

#### Airflow UI

- Open the Apache Airlfow UI: [http://localhost:8080/](http://localhost:8080/).

### Notes

#### DB reset

Whenever you re-build the image or get airflow database issues, it's advised to reset the db:

```bash
./mwaa-local-env reset-db
```

### step five: Setting connections and variables

We need some connections and variables to be set up inorder to run Airflow.
Run the [Airflow Local Setup DAG](http://localhost:8080/dags/airflow_local_setup/grid) to set up local connections and variables.

### Secrets

We use AWS Secrets to store configuration variables and sensitive information. We currently cannot access them in local development. To enable authentication, create a `.env` file in the root (data) folder and add the variables there with the same key as in AWS Secrets, then use the `Secrets.get_secret(str)` function from `airflow/dags/deel_custom_packages/utils/aws_utils.py` to retrieve them. While running locally, your application will get secrets from the `.env` file, and from AWS secrets when running in production.

## FAQs

The following section contains common questions and answers you may encounter when using your Docker container image.

### Fernet Key InvalidToken

A Fernet Key is generated during image build (`./mwaa-local-env build-image`) and is durable throughout all
containers started from that image. This key is used to [encrypt connection passwords in the Airflow DB](https://airflow.apache.org/docs/apache-airflow/stable/security/secrets/fernet.html).
If changes are made to the image and it is rebuilt, you may get a new key that will not match the key used when
the Airflow DB was initialized, in this case you will need to reset the DB (`./mwaa-local-env reset-db`).

## License

This library is licensed under the MIT-0 License. See the LICENSE file.
