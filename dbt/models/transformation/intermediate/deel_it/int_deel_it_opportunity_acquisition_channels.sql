-- int_deel_it_opportunity_acquisition_channels

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with opportunities as (

    select
        id as opportunity_id,
        lead_source_category,
        lead_source
    from {{ ref('stg_hofy_s3__salesforce_opportunities') }}
    where not is_deleted

),

acquisition_channel_l2 as (

    select
        raw_lead_source,
        raw_lead_source_category,
        customer_acquisition_channel_l1
    from {{ ref('stg_seeds__deel_it_acquisition_channel_taxonomy') }}
    where raw_lead_source is not null

),

acquisition_channel_l1 as (

    select distinct
        raw_lead_source_category,
        customer_acquisition_channel_l1
    from {{ ref('stg_seeds__deel_it_acquisition_channel_taxonomy') }}
    where raw_lead_source is null

),

channels as (

    select
        opportunities.opportunity_id,
        coalesce(
            acquisition_channel_l2.customer_acquisition_channel_l1,
            acquisition_channel_l1.customer_acquisition_channel_l1,
            'Not in Salesforce'
        ) as customer_acquisition_channel_l1
    from opportunities
        left join acquisition_channel_l2
            on
                opportunities.lead_source
                = acquisition_channel_l2.raw_lead_source
                and opportunities.lead_source_category
                = acquisition_channel_l2.raw_lead_source_category
                and opportunities.lead_source is not null
        left join acquisition_channel_l1
            on
                opportunities.lead_source_category
                = acquisition_channel_l1.raw_lead_source_category
                and opportunities.lead_source is null

),

final as (

    select
        opportunity_id,
        customer_acquisition_channel_l1
    from channels

)

select *
from final
