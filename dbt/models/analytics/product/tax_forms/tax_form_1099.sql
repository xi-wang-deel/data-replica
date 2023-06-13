-- tax_form_1099.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product',
    tags = ['daily']
    )
}}

with final as (
    select {{ dbt_utils.star(from=ref('stg_deel_public__tax_form_1099'), except=['data']) }}
    from {{ ref('stg_deel_public__tax_form_1099') }}
)

select *
from final
