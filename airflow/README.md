# Accessing the Airflow UI

To access the Airflow UI, ensure you have the appropriate permissions for AWS Managed Workflows for Apache Airflow (MWAA). Follow the steps below to verify your access, generate the SSO token, and obtain the access link.

## Prerequisites

1. **AWS Account Access**: Ensure you have access to the AWS account where the MWAA environment is hosted.
2. **AWS CLI:** Install the aws cli
3. On a new terminal window execute the below (you'll will only need to run this once):

```shell
cd airflow;
make
```

## Steps to Access Airflow UI

On a new terminal window, run the appropriate command based on the environment you wish to access:

- For the production environment:

  ```shell
  airflow-login prod
  ```
- For the development environment:

  ```shell
  airflow-login dev
  ```

Once redirected to the browser, you will land on an AWS page. Click **"Confirm and Continue"**, followed by **"Allow access"** on the subsequent page.

Return to the terminal, where a link will be displayed. Click the link to complete the process and access the Airflow UI.

### Notes

- Verify that your AWS credentials are properly configured on your local machine or the environment where the script will be executed.
- Keep in mind that the SSO token is time-sensitive and may expire after a specific duration. If you face any issues accessing the Airflow UI, rerun the script to regenerate the token.
