-- legalpad_product_google_drive_directories.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'unique_id',
    tags = ['legalpad_product']
  )
}}

with final as (
    select *
    from {{ ref('stg_legalpad_product__google_drive_directories') }}
)

select *
from final
