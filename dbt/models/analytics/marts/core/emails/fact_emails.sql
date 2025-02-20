-- fact_emails.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'platform',
    tags = ['daily', 'emails']
) }}

with final as (
    select *
    from {{ ref('int_emails') }}
)

select *
from final
