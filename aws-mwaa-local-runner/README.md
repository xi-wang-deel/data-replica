# About aws-mwaa-local-runner

This repository provides a command line interface (CLI) utility that replicates an Amazon Managed Workflows for Apache Airflow (MWAA) environment locally.

This image was customised for our use case at Deel and cloned originally from: https://github.com/aws/aws-mwaa-local-runner/tree/v2.10.3

## About the CLI

The CLI builds a Docker container image locally that’s similar to a MWAA production image. This allows you to run a local Apache Airflow environment to develop and test DAGs, custom plugins, and dependencies before deploying to MWAA.

## Pre-requisites

Before running the setup scripts, make sure:

- if installed wihthout brew, move docker desktop to bin to unistall both docker desktop and docker CLI.
- Generate a rsa key to connect to Snowflake. See [guide](https://docs.snowflake.com/en/user-guide/key-pair-auth) on how to generate one and add to your user. (Only users with the SECURITYADMIN role or higher can alter a user.)

## MWAA Local Setup Script

The `mwaa-local-setup.py` script is designed to simplify the initial setup of your local MWAA environment. This script automates the configuration of necessary connections and variables required for running Apache Airflow locally.

#### How to Use

The script is executed in 2 stages: One to setup the docker environment and another to setup Airflow related configs.

#### Setup Docker Environment

This script will setup the Docker environment and generate a `.env` file with all the required environment variables.

1. **Navigate to the Script Location**: Ensure you are in the `aws-mwaa-local-runner` directory.
2. **Run the Script**: Execute the script using Python.

```bash
python mwaa-local-setup.py setup_docker
```

3. **Enable VirtioFS, VZ, and VZ Option**: Once the script completes, open Rancher Desktop, go to the preferences, and enable VirtioFS, VZ, and VZ Option under the Virtual Machine section (Check both the Volumes and Emulation tabs).
   Also, disable Kubernetes under the Kubernetes section. After you apply the changes, Rancher will restart its services.
   Wait until they're up and running.
4. **Setup the .env file**: Open the .env file located in the repo's root folder, and fill out the user inputs section (EMAIL, PASSPHRASE and QUERY_TAG).

#### Steup Airflow

Once the Docker environment setup is complete, it's time to setup Airflow.
The script will build the airflow image, setup the airflow connections, variables and the dbt profile.

1. **Navigate to the Script Location**: Ensure you are in the `aws-mwaa-local-runner` directory.
2. **Run the Script**: Execute the script using Python.

```bash
python mwaa-local-setup.py setup_airflow
```

Let the script complete and hopefully you now have a local airflow instance ready to be used!

You can check all generated files in `aws-mwaa-local-runner/deel-airflow`.

## Get started

To run the airflow container we will use the `mwaa-local-env` CLI app.
Make sure that you're on the `aws-mwaa-local-runner` folder, before running the below commands.

**To start the container**:

```bash
./mwaa-local-env start
```

**To stop the container**

Press `control+c` in the terminal window where the container is running.

**To Build the image**

**Note**: You only need to re-build the image, if changes are made to it or you've made changed your Docker environment.
It takes several minutes to build the Docker image locally. Ensure you are not connected to the VPN, otherwise you will encounter download issues.

```bash
./mwaa-local-env build-image
```

**See all available commands**

```bash
./mwaa-local-env help
```

**Setup AWS SSO**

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
