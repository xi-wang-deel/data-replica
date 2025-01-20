from kubernetes.client import V1EnvVar, V1EnvVarSource, V1SecretKeySelector


def secrets_and_env_vars():
    ai_server_secrets = [
        # these secrets should exist in
        # https://eu-west-1.console.aws.amazon.com/secretsmanager/secret?name=%2Fai-server%2Fprod%2Fdoppler&region=eu-west-1
        "SLACK_WEBHOOK_AI_TEST",
    ]

    ai_projects_secrets = []

    local_secrets = {
        # These are env vars not stored in aws. The key will be the env var name, the value will be the value
        "SUB_ENVIRONMENT": "prod",
        "DOPPLER_ENVIRONMENT": "local",
        "SLACK_WEBHOOK_FINCRIME": "https://hooks.slack.com/services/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",
        "SLACK_WEBHOOK_TM": "https://hooks.slack.com/services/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",
    }
    output = []
    for secret in ai_server_secrets:
        output.append(
            V1EnvVar(
                name=secret,
                value_from=V1EnvVarSource(
                    secret_key_ref=V1SecretKeySelector(
                        name="ai-server-prod-doppler-external-secret",
                        key=secret
                    )
                )
            )
        )

    for secret in ai_projects_secrets:
        output.append(
            V1EnvVar(
                name=secret,
                value_from=V1EnvVarSource(
                    secret_key_ref=V1SecretKeySelector(
                        name="ai-projects-prod-external-secret",
                        key=secret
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
