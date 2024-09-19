-- fact_email_templates.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'platform',
    tags = ['daily', 'emails']
) }}

with public_templates as (
    select *
    from {{ ref('stg_deel_public__email_templates') }}
    qualify row_number() over (partition by template_name order by created_at desc) = 1
),

final as (
    select
        pub.email_template_id as template_id,
        pub.created_at,
        pub.template_name,
        pub.description as subject,
        pub.description,
        pub.audience,
        pub.owner_team,
        pub.is_template_disabled,
        pub.delete_reason,
        aws.sendgrid_template_id
    from
        public_templates as pub
        left join {{ ref('stg_aws_email_templates') }} as aws
            on pub.template_name = aws.template_name
)

select *
from final
