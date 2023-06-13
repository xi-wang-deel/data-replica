-- tax_form_summaries.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product',
    tags = ['hourly']
    )
}}

with final as (
    select *
    from {{ ref('stg_deel_public__tax_form_summaries') }}
)

select *
from final
