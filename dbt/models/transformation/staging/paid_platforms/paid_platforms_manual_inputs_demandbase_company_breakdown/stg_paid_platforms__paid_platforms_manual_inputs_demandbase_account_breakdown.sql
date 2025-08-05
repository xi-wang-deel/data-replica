-- stg_paid_platforms__paid_platforms_manual_inputs_demandbase_account_breakdown.sql

{{ config(
    materialized = 'table',
    schema = 'paid_platforms_deel',
    tags = ['daily']
  )
}}

with demandbase_company_breakdown as (
    select distinct
        try_to_date(date) as traffic_date,
        lower(source) as platform_source,
        lower(medium) as platform_medium,
        lower(campaign) as campaign_name,
        salesforce_account_id as account_id,
        lower(salesforce_company_name) as account_name,
        nullif(replace(click, ',', ''), '')::float as num_clicks,
        nullif(replace(impression, ',', ''), '')::float as num_impressions,
        nullif(replace(replace(cost, ',', ''), '$', ''), '')::float as cost
    from {{ source('google_sheets_inhouse_ingestion', 'paid_platforms_manual_inputs_demandbase_company_breakdown') }}
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key([
            'traffic_date',
            'campaign_name',
            'account_id'
            ]
        ) }} as unique_key,
        *
    from demandbase_company_breakdown
)

select * from final
