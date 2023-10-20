-- fact_email_templates.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'emails',
    tags = ['daily', 'emails']
) }}

with public_templates as (
    select *
    from {{ ref('stg_deel_public__email_templates') }}
    qualify row_number() over (partition by template_name order by created_at desc) = 1
),

final as (
    select
        aws.template_id,
        'aws' as template_source,
        aws.template_created_at,
        aws.template_name,
        aws.subject,
        pub.description,
        pub.audience,
        pub.owner_team,
        pub.is_template_disabled,
        pub.delete_reason,
        aws.sendgrid_template_id
    from
        {{ ref('stg_aws_email_templates') }} as aws
        left join public_templates as pub
            on pub.template_name = aws.template_name
)

select *
from final
