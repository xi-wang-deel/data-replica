-- int_account_user_property_assignment.sql

{{ config(
   materialized = 'table',
   schema = 'marketing',
   tags = ['salesforce']
 )
}}

{% set marketing_qualified_score_threshold = 100 %}
-- a cooldown period during which a prospect cannot re-MQLed
{% set marketing_qualified_cooldown_days = 90 %}

with events as (
    select * from {{ ref('int_lead_scoring_events') }}
),

account_users as (
    select * from {{ ref('int_account_users') }}
    where has_excluded_email_domain = false -- only include users with accepted email domains
),

open_opportunities as (
    select * from {{ ref('stg_salesforce_deel__opportunities_daily') }}
    where
        partition_date >= '2025-03-10' -- scoring starts only from March 2025
        and stage_name not in ('Closed Won', 'Closed Lost', 'Pre-Qualification')
),

events_with_opportunities as (
    select
        e.*,
        -- check if the main POC has an open opportunity at the time of the event
        max(coalesce(oo.id is not null, false)) as event_has_open_opportunity
    from events as e
        left join account_users as au
            on e.account_user_id = au.account_user_id
        left join open_opportunities as oo
            on
                au.contact_id = oo.main_poc_c
                and e.event_at >= oo.partition_date
    group by all
),

events_ordered as (
    select
        *,
        row_number() over (partition by account_user_id order by event_at) as row_num
    from events_with_opportunities
),

recursive_scoring as (
    -- Base case: first row for each user
    select
        *,
        -- if the first row >= threshold, display the threshold and mark as reset; otherwise simply accumulate
        iff(event_score >= {{ marketing_qualified_score_threshold }}, {{ marketing_qualified_score_threshold }}, event_score) as score_since_reset,
        -- score_reset_flag indicates that this row triggered a reset
        iff(event_score >= {{ marketing_qualified_score_threshold }}, 1, 0) as score_reset_flag,
        -- if we did reset on this row, record last_reset_at as event_at, else null
        iff(event_score >= {{ marketing_qualified_score_threshold }}, event_at, null) as last_reset_at,
        -- initialize reset_group
        1 as reset_group
    from events_ordered
    where row_num = 1

    union all

    -- Recursive step: process subsequent rows
    select
        eo.*,
        -- if the previous row was a reset use 0 as the starting accumulator; otherwise continue with the previous row's accumulated score
        case
            when (iff(rs.score_reset_flag = 1, 0, rs.score_since_reset) + eo.event_score) >= {{ marketing_qualified_score_threshold }}
                then {{ marketing_qualified_score_threshold }}
            else (iff(rs.score_reset_flag = 1, 0, rs.score_since_reset) + eo.event_score)
        end as score_since_reset,
        case
            when (iff(rs.score_reset_flag = 1, 0, rs.score_since_reset) + eo.event_score) >= {{ marketing_qualified_score_threshold }}
                then 1
            else 0
        end as score_reset_flag,
        -- if a new reset is triggered, update last_reset_at to this event’s timestamp
        case
            when (iff(rs.score_reset_flag = 1, 0, rs.score_since_reset) + eo.event_score) >= {{ marketing_qualified_score_threshold }}
                then eo.event_at
            else rs.last_reset_at
        end as last_reset_at,
        -- if the parent row triggered a reset, *this* row starts a new group; otherwise stay in the parent's group
        iff(rs.score_reset_flag = 1, rs.reset_group + 1, rs.reset_group) as reset_group
    from recursive_scoring as rs
        inner join events_ordered as eo
            on
                rs.account_user_id = eo.account_user_id
                and rs.row_num + 1 = eo.row_num
),

property_flagged as (
    select
        *,
        datediff(
            'day',
            lag(last_reset_at) over (
                partition by account_user_id
                order by event_at
            ),
            last_reset_at
        ) as days_since_last_reset,
        /* MQL Conditions:
        - Achieve threshold score (100) after last reset.
        - Enforce 90-day cooldown before requalifying as MQL.
        - Exception: Immediate MQL if reason includes 'Demo' and contact has no open opportunity.
        */
        iff(
            score_reset_flag = 1
            and (
                (days_since_last_reset is null or days_since_last_reset >= {{ marketing_qualified_cooldown_days }})
                or (marketing_qualified_reason like ('% Demo') and event_has_open_opportunity = false)
            ),
            'marketing_qualified_reason',
            null
        ) as property
    from recursive_scoring
),

-- Get the last event that qualified the user
-- if the last event doesn't have a direct associated marketing_qualified reason, fallback to the last of the reset group
last_main_event_attributes as (
    select
        account_user_id,
        reset_group,
        max_by(marketing_qualified_reason, event_at) as reset_group_last_marketing_qualified_reason,
        max_by(event_category, event_at) as reset_group_last_event_category,
        max_by(event_payload, event_at) as reset_group_last_event_payload
    from property_flagged
    where marketing_qualified_reason is not null
    group by 1, 2
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['pf.account_user_id', 'pf.event_at', 'pf.property']) }} as unique_key,
        pf.account_user_id,
        pf.event_lifecycle_status,
        pf.event_products_of_interest as products_of_interest, -- for funnel view
        pf.property,
        pf.event_at as property_assigned_at,
        pf.event_label,
        -- if the last event doesn't have a direct associated marketing_qualified reason, fallback to the last of the reset group
        coalesce(pf.marketing_qualified_reason, lmea.reset_group_last_marketing_qualified_reason) as property_value,
        min(iff(pf.marketing_qualified_reason is null, lmea.reset_group_last_event_category, pf.event_category)) as event_category,
        -- latest event that qualified the user
        iff(pf.marketing_qualified_reason is null, lmea.reset_group_last_event_payload, pf.event_payload) as property_event_payload
    from property_flagged as pf
        left join last_main_event_attributes as lmea
            on
                pf.account_user_id = lmea.account_user_id
                and pf.reset_group = lmea.reset_group
    -- only records with property assignments
    where
        pf.property is not null
        and property_value is not null
    group by all
)

select * from final
qualify row_number() over (partition by unique_key order by event_category asc) = 1
