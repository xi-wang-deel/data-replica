-- stg_paid_platforms__funnel_data_linkedin_account_breakdown.sql

{{ config(
    materialized = 'table',
    schema = 'paid_platforms_deel',
    tags = ['daily']
  )
}}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key([
            'date',
            'campaign_id__linkedin',
            'campaign__linkedin',
            'company_id__linkedin',
            'company__linkedin'
            ]
        ) }} as unique_key,
        date as traffic_date,
        campaign_id__linkedin as campaign_id,
        lower(campaign__linkedin) as campaign_name,
        company_id__linkedin as account_id,
        lower(company__linkedin) as account_name,
        'linkedin' as platform_source,
        sum(total_engagements__linkedin) as num_engagements,
        sum(clicks) as num_clicks,
        sum(landing_page_clicks__linkedin) as num_lp_clicks,
        sum(impressions) as num_impressions,
        sum(cost) as cost
    from {{ source('funnel__nig9bo63rtl_nmjzfyy', 'funnel_data_linkedin') }}
    /*Filtering data_source_id which corresponds to Linkedin's company/campaign breakdown of platform data*/
    where data_source_id = '010a4cdc-fea3-4247-826f-778b0b8959ca'
    group by all
)

select * from final
