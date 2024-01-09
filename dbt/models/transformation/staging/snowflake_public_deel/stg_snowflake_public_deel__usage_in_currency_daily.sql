-- stg_snowflake_public_deel__usage_in_currency_daily.sql

{{
  config(
    materialized = 'view',
    schema = 'snowflake_public',
    tags = ['bi_daily']
  )
}}

with final as (
    select
        -- IDs
        contract_number,

        -- Strings
        organization_name,
        account_name,
        account_locator,
        region,
        service_level,
        upper(
            case
                when usage_type = 'adjustment-cloud services' then 'adjustment_cloud_services'
                when usage_type = 'data transfer' then 'data_transfer'
                when usage_type = 'snowpipe' then 'snowpipe'
                when usage_type = 'overage-cloud services' then 'overage_cloud_services'
                when usage_type = 'overage-storage' then 'overage_storage'
                when usage_type = 'compute' then 'compute'
                when usage_type = 'storage' then 'storage'
                when usage_type = 'cloud services' then 'cloud_services'
                when usage_type = 'adj for incl cloud services' then 'adj_for_incl_cloud_services'
                when usage_type = 'overage-compute' then 'overage_compute'
                when usage_type = 'overage-adj for incl cloud services' then 'overage_adj_for_incl_cloud_services'
                when usage_type = 'automatic clustering' then 'automatic_clustering'
            end
        ) as usage_type,
        balance_source,

        currency,


        -- Numerics
        usage,
        usage_in_currency,

        -- Booleans

        -- Dates
        usage_date

        -- Timestamp

    from {{ source('snowflake_org_usage', 'usage_in_currency_daily') }}
)

select *
from final
