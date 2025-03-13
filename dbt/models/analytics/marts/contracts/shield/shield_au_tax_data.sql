-- shield_au_tax_data.sql
{{
  config(
    materialized = 'view',
    unique_key = 'tax_data_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'shield',
    tags = ['daily']
  )
}}


with final as (
    select *
    from {{ ref('stg_deel_public__tax_data') }}
)

select *
from final
