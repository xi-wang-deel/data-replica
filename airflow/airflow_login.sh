#!/bin/bash
ENVIRONMENT=$1
AIRFLOW_VERSION=$(cat "$(dirname "$0")/VERSION" | tr . _)

if [ "$ENVIRONMENT" != "prod" ] && [ "$ENVIRONMENT" != "dev" ]; then
  echo "Invalid environment: $ENVIRONMENT. Please use 'prod' or 'dev'."
  exit 1
fi

if [ "$ENVIRONMENT" = "prod" ]; then
  ENV_NAME=airflow-prod_$AIRFLOW_VERSION
  PROFILE_NAME=prod-airflow

else
  # temporary workaround until the real DEV environment is setup.
  ENV_NAME=airflow-upgrade
  PROFILE_NAME=prod-airflow
  ENVIRONMENT=prod
  STAGING=-staging
fi

if ! aws sts get-caller-identity --profile $PROFILE_NAME &> /dev/null; then
  echo "No active AWS session found for profile $PROFILE_NAME. Attempting to login..."
  aws sso login --profile $PROFILE_NAME
  if ! aws sts get-caller-identity --profile $PROFILE_NAME &> /dev/null; then
    echo "Failed to login to AWS SSO for profile $PROFILE_NAME. Please try again."
    exit 1
  fi
fi

# remove the $STAGING var once the DEV environment is setup.
HOST=airflow-webserver$STAGING.$ENVIRONMENT.deel
YOUR_URL="https://$HOST/aws_mwaa/aws-console-sso?login=true#"
WEB_TOKEN=$(aws mwaa create-web-login-token --profile $PROFILE_NAME --name $ENV_NAME --query WebToken --output text)
echo "$YOUR_URL$WEB_TOKEN"
