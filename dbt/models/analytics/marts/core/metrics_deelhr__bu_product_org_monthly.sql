-- metrics_deelhr__bu_product_org_monthly

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core',
    unique_key = 'unique_key',
    tags = ['daily', 'core']
  )
}}


with final as (
    select * from {{ ref('int_organization_deelhr_monthly') }}
)

select * from final
