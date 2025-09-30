-- stg_paid_platforms__stackadapt_account_breakdown

{{ config(
    materialized = 'table',
    schema = 'paid_platforms_deel',
    tags = ['daily']
  )
}}

with stackadapt_raw as (
    select
        -- The date format is inconsistent in the source data, so we need to handle both formats
        coalesce(try_to_date(date, 'YYYY-MM-DD'), try_to_date(date, 'YYYY/MM/DD HH24:MI:SS')) as traffic_date,
        'stackadapt' as platform_source,
        lower(campaign_name) as campaign_name,
        lower(abm_company) as account_name,
        creative_id as ad_id,
        lower(creative_name) as ad_name,
        impressions as num_impressions,
        video_started as num_video_started,
        video_completed as num_video_completed,
        replace(media_cost, '$', '')::float as cost,
        _fivetran_synced as fivetran_synced
    from {{ source('email', 'stackadapt_abm') }}
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(
            ['account_name', 'traffic_date', 'campaign_name', 'ad_id']
        ) }} as unique_key,
        *
    from stackadapt_raw
    where account_name is not null
    qualify row_number() over (partition by unique_key order by fivetran_synced desc) = 1
)

select * from final
