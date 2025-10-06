-- int_deel_it_lead_to_opportunity

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with leads as (

    select
        id as lead_id,
        opportunity_id,
        created_at,
        account_id
    from {{ ref('stg_hofy_s3__salesforce_leads') }}
    where not is_deleted

),

opportunities as (

    select
        id as opportunity_id,
        account_id,
        created_at
    from {{ ref('stg_hofy_s3__salesforce_opportunities') }}
    where not is_deleted

),

opportunity_to_lead_rank as (

    select
        leads_joined.lead_id,
        opportunities.opportunity_id,
        row_number() over (
            partition by opportunities.opportunity_id
            order by leads_joined.created_at desc
        ) as idx_lead_reverse_sequence,
        row_number() over (
            partition by leads_joined.lead_id
            order by opportunities.created_at asc
        ) as idx_opportunity_sequence
    from opportunities
        left join leads as leads_joined
            on
                opportunities.account_id = leads_joined.account_id
                and opportunities.created_at >= leads_joined.created_at

    -- exclude all opportunities where at least one lead has already been assigned
    where opportunities.opportunity_id not in (
        select leads.opportunity_id
        from leads
        where leads.opportunity_id is not null
    )

),

-- we want the last lead to occur before the opportunity
-- AND each lead to only map to the most recent opportunity after it
opportunity_to_lead as (

    select
        opportunity_to_lead_rank.lead_id,
        opportunity_to_lead_rank.opportunity_id
    from opportunity_to_lead_rank
    where
        opportunity_to_lead_rank.idx_lead_reverse_sequence = 1
        and opportunity_to_lead_rank.idx_opportunity_sequence = 1

),

lead_to_opportunity as (

    select
        leads.lead_id,
        coalesce(
            leads.opportunity_id,
            opportunity_to_lead.opportunity_id
        ) as opportunity_id
    from leads
        left join opportunity_to_lead
            on leads.lead_id = opportunity_to_lead.lead_id

),

final as (

    select
        lead_id,
        opportunity_id
    from lead_to_opportunity

)

select *
from final
