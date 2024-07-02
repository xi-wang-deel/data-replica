-- metrics_deelhr__bu_product_org_daily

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
    select
        unique_key,
        reporting_month,
        organization_id,
        business_unit,
        primary_product_code,
        monthly_sum_features_used
    from {{ ref('int_organization_deelhr_monthly') }}
)

select * from final
