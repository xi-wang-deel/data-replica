-- organization_access_entitlements.sql

{{
  config(
    materialized = 'table', -- Leave as Table, necessary for Secure Sharing
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'ddd_admin',
    tags = ['ddd', 'ddd_source'],
    )
}}

with final as (
    select
        organization_id_raw,
        organization_id,
        snowflake_account,
        cloud_region
    from {{ ref('seed__organization_access_entitlements') }}
)

select *
from final
