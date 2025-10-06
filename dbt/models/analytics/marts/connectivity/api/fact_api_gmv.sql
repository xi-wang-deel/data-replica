-- fact_api_gmv.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'connectivity',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        unique_key as pk,
        request_id,
        organization_id,
        resource_id,
        hourly_report_id,
        contract_oid,
        api_resource,
        api_version,
        api_service,
        request_type,
        api_endpoint,
        gmv_amount_usd,
        processed_at
    from {{ ref('int_api_gmv') }}

)

select *
from final
