{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "emails",
    tags = ["daily", "emails"]
) }}

select
    aws.template_id,
    'aws' as template_source,
    aws.template_created_at,
    aws.template_name,
    aws.subject,
    aws.sendgrid_template_id,
    aws.template_data
from {{ ref('stg_aws_email_templates') }} aws
