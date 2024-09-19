-- dim_custom_termination_reasons.sql

{{
    config(
        materialized = 'table',
        database = env_var('SNOWFLAKE_ANALYTICS_DB'),
        schema = 'onboarding',
        tags = ['hourly', 'product']
    )
}}

with final as (
    select
        custom_termination_reason_id,
        organization_id,
        name,
        description,
        suggested_termination_reason,
        created_at,
        updated_at,
        cancelled_at,
        hiring_types
    from
        {{ ref('stg_deel_public__custom_termination_reasons') }}
)

select *
from final
