-- int_deel_it_accounts_acquisition_channel

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with opportunities as (

    select
        account_id,
        created_at,
        lead_source_category,
        lead_source
    from {{ ref('stg_hofy_s3__salesforce_opportunities') }}
    where
        not is_deleted
        and account_id is not null

),

leads as (

    select
        account_id,
        created_at,
        lead_source_category,
        lead_source
    from {{ ref('stg_hofy_s3__salesforce_leads') }}
    where
        not is_deleted
        and account_id is not null

),

records as (

    select
        account_id,
        true as is_opportunity,
        created_at,
        lead_source_category,
        lead_source,
        lead_source is not null as is_valid_lead_source,
        lead_source_category is not null as is_valid_lead_source_category
    from opportunities

    union distinct

    select
        account_id,
        false as is_opportunity,
        created_at,
        lead_source_category,
        lead_source,
        lead_source is not null as is_valid_lead_source,
        lead_source_category is not null as is_valid_lead_source_category
    from leads

),

indexed_records as (

    select
        account_id,
        created_at,
        lead_source_category,
        lead_source,
        is_opportunity,
        is_valid_lead_source,
        row_number() over (
            partition by account_id
            order by
                is_valid_lead_source desc,
                is_valid_lead_source_category desc,
                is_opportunity desc,
                created_at desc
        ) as idx_latest_complete_lead_source
    from records

),

raw_salesforce_channels as (

    select
        account_id,
        created_at,
        lead_source_category,
        lead_source
    from indexed_records
    where idx_latest_complete_lead_source = 1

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

mapped_channels as (

    select
        raw_salesforce_channels.account_id,
        raw_salesforce_channels.created_at,
        raw_salesforce_channels.lead_source_category,
        raw_salesforce_channels.lead_source,
        coalesce(
            acquisition_channel_l2.customer_acquisition_channel_l1,
            acquisition_channel_l1.customer_acquisition_channel_l1
        ) as customer_acquisition_channel_l1
    from raw_salesforce_channels
        left join acquisition_channel_l2
            on
                raw_salesforce_channels.lead_source = acquisition_channel_l2.raw_lead_source
                and raw_salesforce_channels.lead_source_category = acquisition_channel_l2.raw_lead_source_category
                and raw_salesforce_channels.lead_source is not null
        left join acquisition_channel_l1
            on
                raw_salesforce_channels.lead_source_category = acquisition_channel_l1.raw_lead_source_category
                and raw_salesforce_channels.lead_source is null

),

final as (

    select
        account_id,
        created_at,
        lead_source_category,
        lead_source,
        case
            when
                lead_source_category is null
                and lead_source is null
                then 'Not in Salesforce'
            when
                customer_acquisition_channel_l1 is null
                and (
                    lead_source_category is not null
                    or lead_source is not null
                )
                then 'Not Mapped'
            else customer_acquisition_channel_l1
        end as customer_acquisition_channel_l1
    from mapped_channels

)

select *
from final
