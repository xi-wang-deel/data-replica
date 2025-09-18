-- int_gong_call_product_enriched.sql

{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['bi_daily']
) }}

-- aggregate on the tracker mapping to get the total by 9 primary product codes

with call_trackers as (
    select *
    from {{ ref('int_gong_call_trackers') }}
),

call_conversation_contexts as (
    select
        conversation_key,
        object_id as opportunity_id
    from {{ ref('stg_gong_data_cloud__conversation_contexts') }}
    where object_type = 'opportunity' -- filter for only opportunity objects
),

salesforce_opp_line_items as ( -- need to add a cte to grab the minimum stage for all opps associated with a call
    select
        os.opportunity_id,
        os.partition_date,
        os.stage_name,
        oli.primary_product_code,
        case
            when os.stage_name = 'Interest' then '0 - Interest'
            when os.stage_name = 'Pre-Qualification' then '1 - Pre-Qualification'
            when os.stage_name like 'Sales Qualified%' then '2 - Sales Qualified'
            when os.stage_name like 'Evaluation%' then '3 - Evaluation'
            when os.stage_name like '%Proposal%' then '4 - Proposal \ Negotiation'
            when os.stage_name = 'Mutual Agreement' then '5 - Mutual Agreement'
            when os.stage_name = 'Onboarding' then '6 - Onboarding'
            when os.stage_name = 'Closed Won' then '7 - Closed Won'
            when os.stage_name = 'Closed Lost' then '8- Closed Lost'
        end as stage_name_ordered
    from {{ ref ('int_salesforce_opportunities_daily') }} as os

        left join {{ ref ('int_salesforce_opportunity_line_items') }} as oli
            on os.opportunity_id = oli.opportunity_id
),


product_enriched as (
    select
        ct.conversation_id,
        ct.conversation_key,
        ct.call_language,
        ct.conversation_primary_product_code,
        sli.opportunity_id,
        sli.stage_name,
        sli.stage_name_ordered,
        max(ct.call_duration_minutes) as total_call_duration_minutes,
        max(ct.number_of_attendees) as total_attendees,
        max(ct.number_of_deel_attendees) as total_deel_attendees,
        sum(ct.tracker_count) as total_product_mentions,
        max(ct.conversation_start_date) as conversation_start_date
    from call_trackers as ct

        left join call_conversation_contexts as cc
            on ct.conversation_key = cc.conversation_key

        left join salesforce_opp_line_items as sli
            on
                cc.opportunity_id = sli.opportunity_id
                and ct.conversation_start_date = sli.partition_date
                and ct.conversation_primary_product_code = sli.primary_product_code

    group by all

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['conversation_id', 'conversation_primary_product_code']) }} as unique_key,
        conversation_id,
        conversation_key,
        conversation_primary_product_code,
        opportunity_id,
        call_language,
        stage_name as min_stage_name,
        total_call_duration_minutes,
        total_attendees,
        total_deel_attendees,
        total_product_mentions,
        conversation_start_date
    from product_enriched
    qualify row_number() over (partition by conversation_id, conversation_primary_product_code order by stage_name_ordered) = 1

)

select * from final
