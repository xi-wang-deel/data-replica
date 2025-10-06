from kubernetes.client import V1EnvVar, V1EnvVarSource, V1SecretKeySelector


def secrets_and_env_vars():
    ai_server_secrets = {
        # these secrets should exist in
        # https://eu-west-1.console.aws.amazon.com/secretsmanager/secret?name=%2Fai-server%2Fprod%2Fdoppler&region=eu-west-1
        # the key is the new key in the pod and the value is the key in the secret manager
        "BASE_BUCKET": "BASE_BUCKET",
        "DATABASE_URL": "DATABASE_URL",
        # "EMPLOYER_COST_URL": "EMPLOYER_COST_URL",
        "GOOGLE_VISION_KEY": "GOOGLE_VISION_KEY",
        "KENDRA_INDEX": "KENDRA_INDEX",
        "OCR_BUCKET": "OCR_BUCKET",
        "OPENAI_API_KEY": "OPENAI_API_KEY",
        "OPENAI_KEY": "OPENAI_API_KEY",
        # "SALARY_INSIGHTS_URL": "SALARY_INSIGHTS_URL",
        "WIKI_DATABASE_URL": "WIKI_DATABASE_URL",
    }

    ai_projects_secrets = {
        "ENVIRONMENT": "ENVIRONMENT",
        "INTERNAL_SECRET": "INTERNAL_SECRET",
        "NEO4J_DASHBOARD_LINK": "NEO4J_DASHBOARD_LINK",
        "NEO4J_INSTANCE": "NEO4J_INSTANCE",
        "NEO4J_INSTANCE_PASSWORD": "NEO4J_INSTANCE_PASSWORD",
        "SLACK_WEBHOOK_AI_TEST": "SLACK_WEBHOOK_AI_TEST",
        "SLACK_WEBHOOK_GRAPH": "SLACK_WEBHOOK_GRAPH",
        "SNOWFLAKE_ACCOUNT": "SNOWFLAKE_ACCOUNT_DS",
        "SNOWFLAKE_PASSPHRASE": "SNOWFLAKE_PASSPHRASE_DS",
        "SNOWFLAKE_ROLE": "SNOWFLAKE_ROLE_DS",
        "SNOWFLAKE_RSA_KEY": "SNOWFLAKE_RSA_KEY_DS",
        "SNOWFLAKE_USERNAME": "SNOWFLAKE_USERNAME_DS",
        "SNOWFLAKE_WAREHOUSE": "SNOWFLAKE_WAREHOUSE_DS",
        "ZAPIER_WEBHOOK_SOP": "ZAPIER_WEBHOOK_SOP",
        "ZENDESK_API_KEY": "ZENDESK_API_KEY",
    }

    local_secrets = {
        # These are env vars not stored in aws. The key will be the env var name, the value will be the value
        "DOPPLER_ENVIRONMENT": "local",
        "SLACK_WEBHOOK_FINCRIME": "https://hooks.slack.com/services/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",
        "SLACK_WEBHOOK_TM": "https://hooks.slack.com/services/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",
        "SUB_ENVIRONMENT": "prod",
        "ML_S3_MODELS_PATH": "s3://deel-data/deel-data-science/models/contractors_withdrawal_forecast",
    }
    output = []
    for new_key, secret_key in ai_server_secrets.items():
        output.append(
            V1EnvVar(
                name=new_key,
                value_from=V1EnvVarSource(
                    secret_key_ref=V1SecretKeySelector(
                        name="ai-server-prod-doppler-external-secret",
                        key=secret_key
                    )
                )
            )
        )

    for new_key, secret_key in ai_projects_secrets.items():
        output.append(
            V1EnvVar(
                name=new_key,
                value_from=V1EnvVarSource(
                    secret_key_ref=V1SecretKeySelector(
                        name="ai-projects-prod-external-secret",
                        key=secret_key
                    )
                )
            )
        )

    for secret, value in local_secrets.items():
        output.append(
            V1EnvVar(
                name=secret,
                value=value
            )
        )

    return output
