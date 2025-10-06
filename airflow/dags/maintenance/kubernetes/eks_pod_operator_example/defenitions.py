from kubernetes.client import V1EnvVar, V1EnvVarSource, V1SecretKeySelector

env_vars = [
    V1EnvVar(
        name="SNOWFLAKE_USERNAME",
        value_from=V1EnvVarSource(
            secret_key_ref=V1SecretKeySelector(
                name="ai-server-prod-doppler-external-secret",
                key="SNOWFLAKE_USERNAME"
            )
        )
    ),
    V1EnvVar(
        name="SNOWFLAKE_PASSWORD",
        value_from=V1EnvVarSource(
            secret_key_ref=V1SecretKeySelector(
                name="ai-server-prod-doppler-external-secret",
                key="SNOWFLAKE_PASSWORD"
            )
        )
    ),
    V1EnvVar(
        name="SNOWFLAKE_ACCOUNT",
        value_from=V1EnvVarSource(
            secret_key_ref=V1SecretKeySelector(
                name="ai-server-prod-doppler-external-secret",
                key="SNOWFLAKE_ACCOUNT"
            )
        )
    ),
    V1EnvVar(
        name="GOOGLE_VISION_KEY",
        value_from=V1EnvVarSource(
            secret_key_ref=V1SecretKeySelector(
                name="ai-server-prod-doppler-external-secret",
                key="GOOGLE_VISION_KEY"
            )
        )
    ),
    V1EnvVar(
        name="BASE_BUCKET",
        value_from=V1EnvVarSource(
            secret_key_ref=V1SecretKeySelector(
                name="ai-server-prod-doppler-external-secret",
                key="BASE_BUCKET"
            )
        )
    ),
    V1EnvVar(
        name="OCR_BUCKET",
        value_from=V1EnvVarSource(
            secret_key_ref=V1SecretKeySelector(
                name="ai-server-prod-doppler-external-secret",
                key="OCR_BUCKET"
            )
        )
    ),
    V1EnvVar(
        name="SUB_ENVIRONMENT",
        value="prod"
    ),
    V1EnvVar(
        name="DOPPLER_ENVIRONMENT",
        value="local"
    ),
    V1EnvVar(
        name="DATABASE_URL",
        value_from=V1EnvVarSource(
            secret_key_ref=V1SecretKeySelector(
                name="ai-server-prod-doppler-external-secret",
                key="DATABASE_URL"
            )
        )
    ),
    V1EnvVar(
        name="WIKI_DATABASE_URL",
        value_from=V1EnvVarSource(
            secret_key_ref=V1SecretKeySelector(
                name="ai-server-prod-doppler-external-secret",
                key="WIKI_DATABASE_URL"
            )
        )
    ),
    V1EnvVar(
        name="KENDRA_INDEX",
        value_from=V1EnvVarSource(
            secret_key_ref=V1SecretKeySelector(
                name="ai-server-prod-doppler-external-secret",
                key="KENDRA_INDEX"
            )
        )
    ),
    V1EnvVar(
        name="OPENAI_KEY",
        value_from=V1EnvVarSource(
            secret_key_ref=V1SecretKeySelector(
                name="ai-server-prod-doppler-external-secret",
                key="OPENAI_KEY"
            )
        )
    ),
    V1EnvVar(
        name="SLACK_WEBHOOK_FINCRIME",
        value="https://hooks.slack.com/services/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"
    ),
    V1EnvVar(
        name="SLACK_WEBHOOK_TM",
        value="https://hooks.slack.com/services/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"
    ),
    # Didn't exists in SecretManager
    # V1EnvVar(
    #     name="EMPLOYER_COST_URL",
    #     value_from=V1EnvVarSource(
    #         secret_key_ref=V1SecretKeySelector(
    #             name="ai-server-prod-doppler-external-secret",
    #             key="EMPLOYER_COST_URL"
    #         )
    #     )
    # ),
    # V1EnvVar(
    #     name="SALARY_INSIGHTS_URL",
    #     value_from=V1EnvVarSource(
    #         secret_key_ref=V1SecretKeySelector(
    #             name="ai-server-prod-doppler-external-secret",
    #             key="SALARY_INSIGHTS_URL"
    #         )
    #     )
    # ),
    # Variables from ai-projects-prod-external-secret
    V1EnvVar(
        name="ENVIRONMENT",
        value_from=V1EnvVarSource(
            secret_key_ref=V1SecretKeySelector(
                name="ai-projects-prod-external-secret",
                key="ENVIRONMENT"
            )
        )
    ),
    V1EnvVar(
        name="INTERNAL_SECRET",
        value_from=V1EnvVarSource(
            secret_key_ref=V1SecretKeySelector(
                name="ai-projects-prod-external-secret",
                key="INTERNAL_SECRET"
            )
        )
    ),
    V1EnvVar(
        name="SLACK_WEBHOOK_GRAPH",
        value_from=V1EnvVarSource(
            secret_key_ref=V1SecretKeySelector(
                name="ai-projects-prod-external-secret",
                key="SLACK_WEBHOOK_GRAPH"
            )
        )
    ),
    V1EnvVar(
        name="NEO4J_INSTANCE",
        value_from=V1EnvVarSource(
            secret_key_ref=V1SecretKeySelector(
                name="ai-projects-prod-external-secret",
                key="NEO4J_INSTANCE"
            )
        )
    ),
    V1EnvVar(
        name="NEO4J_DASHBOARD_LINK",
        value_from=V1EnvVarSource(
            secret_key_ref=V1SecretKeySelector(
                name="ai-projects-prod-external-secret",
                key="NEO4J_DASHBOARD_LINK"
            )
        )
    ),
    V1EnvVar(
        name="NEO4J_INSTANCE_PASSWORD",
        value_from=V1EnvVarSource(
            secret_key_ref=V1SecretKeySelector(
                name="ai-projects-prod-external-secret",
                key="NEO4J_INSTANCE_PASSWORD"
            )
        )
    ),
]
