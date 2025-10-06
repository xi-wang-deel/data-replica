-- stg_google_sheets_deel__sales_attainment_quotas.sql

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['salesforce'],
    enabled = false
  )
}}

with final as (
    select
        quota_month,
        name as user_name,
        user_id,
        start_date,
        months_in_deel,
        termination_date,
        fully_ramped,
        ramp_percentage,
        segment,
        region,
        subregion,
        role,
        manager,
        new_biz_quota,
        expansion_quota,
        total_quota,
        new_biz_credited_rev,
        expansion_credited_rev,
        total_revenue_credited
    from
        {{ source('google_sheets_inhouse_ingestion', 'sales_attainment_quotas') }}
)

select * from final
