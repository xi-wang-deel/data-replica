# Accessing the Airflow UI

To access the Airflow UI, you need to have the necessary permissions to access AWS Managed Workflows for Apache Airflow (MWAA). Follow the steps below to ensure you have the required access and to generate the SSO token and access link.

## Prerequisites

1. **AWS Account Access**: Ensure you have access to the AWS account where the MWAA environment is hosted.
2. **AWS CLI:** Install the aws cli
3. On a new terminal window execute the below (you'll will only need to run this once):

```shell
cd airflow;
make
```


## Steps to Access Airflow UI

On a new terminal window, depending on which environment you want to login to run:

```shell
airflow-login-prod
```

or 

```shell
airflow-login-dev
```

You'll be directed to the browser to an AWS page just click "Confirm and Continue" and "Allow access" on the following page.

Go back to the terminal, you'll see a link, click it and that's it! 

### Notes

- Ensure your AWS credentials are configured correctly on your local machine or environment where you will run the script.
- The SSO token is time-sensitive and may expire after a certain period. If you encounter issues accessing the Airflow UI, regenerate the token using the script.
