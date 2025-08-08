-- int_salesforce_opportunities_attribution.sql

{{ config(
    schema = 'salesforce',
    materialized = 'table',
    tags = ['daily'],
    enabled = False
) }}

with opportunities_base as (
    select * from {{ ref('int_salesforce_opportunities') }}
),

contact_roles as (
    select * from {{ ref('stg_salesforce_deel__opportunity_contact_roles') }}
),

touchpoints as (
    select * from {{ ref('int_attribution_touchpoints') }}
    where touchpoint_source != 'braze'
),

prospects as (
    select * from {{ ref('int_salesforce_prospects') }}
),

opportunities as (
    select
        opportunity_id,
        opportunity_owner_id,
        opportunity_name,
        opportunity_type,
        opportunity_type_gtm,
        stage_name,
        product_code_list,
        case
            when
                qualifying_source_category in (
                    'Inbound Marketing Direct', 'Inbound Marketing Influenced Demo', 'Direct Website Demo', 'In-App Demo', 'Self Sign Up'
                )
                then 'Inbound Marketing Direct'
            when
                qualifying_source_category in (
                    'Inbound Marketing Influenced', 'Inbound Marketing Influenced Demo with Evidence', 'Marketing Influenced'
                ) then 'Inbound Marketing Influenced'
        end as qualifying_source_category,
        opportunity_created_at,
        sales_qualified_date,
        opportunity_close_date,

        iff(sales_qualified_date is not null, 1, 0) as sales_qualified,
        iff(opportunity_close_date is not null and stage_name = 'Closed Won', 1, 0) as closed_won,
        pipeline_arr_generated,
        pipeline_arr_open,
        closed_won_arr_forecast,
        realized_revenue,
        estimated_sqo_arr_forecast
    from opportunities_base
),

contact_roles_distinct as (
    select distinct
        opportunity_id,
        contact_id
    from contact_roles
),

touchpoints_opportunities as (
    select
        {{ dbt_utils.star(ref('int_attribution_touchpoints'), relation_alias='touchpoints') }},
        opportunities.sales_qualified_date,
        opportunities.opportunity_close_date,
        opportunities.opportunity_id,
        opportunities.opportunity_owner_id,
        opportunities.opportunity_name,
        opportunities.opportunity_type,
        opportunities.opportunity_type_gtm,
        opportunities.stage_name,
        opportunities.product_code_list,
        opportunities.qualifying_source_category,
        opportunities.opportunity_created_at,
        opportunities.sales_qualified,
        opportunities.closed_won,
        opportunities.pipeline_arr_generated,
        opportunities.pipeline_arr_open,
        opportunities.closed_won_arr_forecast,
        opportunities.realized_revenue,
        opportunities.estimated_sqo_arr_forecast
    from
        touchpoints
        left join contact_roles_distinct
            on touchpoints.contact_id = contact_roles_distinct.contact_id
        left join opportunities
            on contact_roles_distinct.opportunity_id = opportunities.opportunity_id
        left join prospects
            on touchpoints.prospect_id = prospects.prospect_id
    where
        touchpoints.touched_at > dateadd('days', -90, prospects.prospect_created_at)
        and touchpoints.touched_at::date <= coalesce(prospects.first_demo_occurred_date, current_timestamp)
),


with_rank as (
    select
        *,
        row_number() over (partition by opportunity_id order by touched_at) as event_rank_asc,
        row_number() over (partition by opportunity_id order by touched_at desc) as event_rank_desc,
        count(touchpoint_id) over (partition by opportunity_id) as num_touches
    from touchpoints_opportunities
),

with_first_touch_boost as (
    select
        *,
        sum(event_rank_asc) over (partition by opportunity_id) as total_rank,
        case
            when event_rank_asc = 1 then 2
            else event_rank_asc
        end as unweighted_position_decay
    from with_rank
),

with_attribution as (
    select
        *,
        case
            when num_touches = 1 then 1.0
            when event_rank_asc = 1 or event_rank_desc = 1 then 0.5
            else 0.0
        end as fifty_fifty_multiplier,
        1.0 * unweighted_position_decay / (total_rank + 1) as multiplier
    from with_first_touch_boost
),

final as (
    select distinct
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['touchpoint_id', 'opportunity_id']) }} as unique_key,
        touchpoint_id,
        opportunity_id,
        opportunity_owner_id,

        --Strings
        opportunity_name,
        opportunity_type,
        opportunity_type_gtm,
        stage_name,
        product_code_list,
        qualifying_source_category,

        -- Numerics
        fifty_fifty_multiplier,
        multiplier,
        sales_qualified,
        closed_won,
        pipeline_arr_generated,
        pipeline_arr_open,
        closed_won_arr_forecast,
        realized_revenue,
        estimated_sqo_arr_forecast,

        -- Milestones
        opportunity_created_at,
        sales_qualified_date,
        opportunity_close_date

    from with_attribution
)

select * from final
