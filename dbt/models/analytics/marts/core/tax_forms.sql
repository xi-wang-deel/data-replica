-- tax_forms.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core',
    tags = ['daily']
    )
}}

with final as (
    select {{ dbt_utils.star(from=ref('stg_deel_public__tax_forms'), except=['data']) }}
    from {{ ref('stg_deel_public__tax_forms') }}
)

select *
from final
