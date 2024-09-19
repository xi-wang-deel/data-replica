-- tax_form_summaries.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core',
    tags = ['daily']
    )
}}

with final as (
    select *
    from {{ ref('stg_deel_public__tax_form_summaries') }}
)

select *
from final
