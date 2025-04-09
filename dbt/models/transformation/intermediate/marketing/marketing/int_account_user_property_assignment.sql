-- int_account_user_property_assignment

{{ config(
   materialized = 'table',
   schema = 'marketing',
   tags = ['salesforce']
 )
}}

{% set marketing_qualified_score_threshold = 100 %}
-- a cooldown period during which a prospect cannot re-MQLed
{% set marketing_qualified_cooldown_days = 90 %}

with scores as (
    select * from {{ ref('account_user_events_scoring_snapshot') }}
),

revenue as (
    select * from {{ ref('fact_revenues_base') }}
),

revenue_streams as (
    select * from {{ ref('stg_deel_revenue__revenue_streams') }}
),

 -- Extract dates where each account had revenue
revenue_by_date as (
    select
        r.account_id,
        r.revenue_date
    from revenue as r
        inner join revenue_streams as rs
            on r.revenue_stream_id = rs.revenue_stream_id
    where rs.is_saas
    group by 1, 2
),

events_unioned as (
    select * from {{ ref('int_account_product_signals') }}
    union
    select * from {{ ref('int_account_user_events') }}
),

events as (
    select
        eu.event_unique_key,
        eu.account_user_id,
        eu.event_category,
        eu.event_action,
        eu.event_at,
        eu.event_label,
        eu.event_engagement_level,
        -- last revenue date before each event
        max(rbd.revenue_date) as max_account_revenue_date
    from events_unioned as eu
        left join revenue_by_date as rbd
            on eu.account_id = rbd.account_id
            and rbd.revenue_date < eu.event_at::date
    group by all
),

account_users as (
    select
        contact_id,
        deel_client_profile_id,
        max_by(account_user_id, account_user_created_at) as account_user_id
    from {{ ref('int_account_users') }}
    group by 1,2
),

open_opportunities as (
    select * from {{ ref('stg_salesforce_deel__opportunities_daily') }}
    where partition_date >= '2025-03-10' -- scoring starts only from March 2025
        and stage_name not in ('Closed Won', 'Closed Lost', 'Pre-Qualification')
),

events_scored as (
    select
        e.*,
        iff(
            datediff('days', e.max_account_revenue_date, e.event_at::date) <= 180, 'existing', 'new'
        ) as event_lifecycle_status,
        coalesce(
            iff(event_lifecycle_status = 'existing', s.existing_business_event_score, s.event_score), 0
        ) as event_score,
        s.marketing_qualified_reason
    from events as e
        inner join scores as s
            on e.event_unique_key = s.unique_key
            -- get the right scores for each event given when it happened
            and e.event_at >= s.dbt_valid_from
            and e.event_at <= coalesce(s.dbt_valid_to, current_timestamp())
),

events_with_opportunities as (
    select
        es.*,
        -- check if the main POC has an open opportunity at the time of the event
        max(coalesce(oo.id is not null, false)) as event_has_open_opportunity
    from events_scored as es
        left join account_users as au
            on es.account_user_id = au.account_user_id
        left join open_opportunities as oo
            on
                au.contact_id = oo.main_poc_c
                and es.event_at >= oo.partition_date
    where es.event_score > 0
    group by all
),

events_ordered as (
    select
        *,
        row_number() over (
            partition by account_user_id
            order by event_at
        ) as row_num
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
        -- create event objects as stringified JSON
        to_json(
            object_construct(
                'event_at', event_at,
                'event_action', event_action,
                'event_category', event_category,
                'event_engagement_level', event_engagement_level,
                'event_label', event_label,
                'event_score', event_score
            )
        ) as event_object,
        -- get the last valid marketing_qualified reason of the reset group
        last_value(marketing_qualified_reason ignore nulls)
            over (
                partition by account_user_id, reset_group
                order by event_at
            )
            as reset_group_last_marketing_qualified_reason,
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
        ) as property,
        listagg(event_object, ', ') over (partition by account_user_id, reset_group) as property_event_history
    from recursive_scoring
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['account_user_id', 'event_at', 'property']) }} as unique_key,
        account_user_id,
        property,
        event_at as property_assigned_at,
        -- if the last event doesn't have a direct associated marketing_qualified reason, fallback to the last of the reset group
        coalesce(marketing_qualified_reason, reset_group_last_marketing_qualified_reason) as property_value,
        property_event_history
    from property_flagged
    -- only records with property assignments
    where
        property is not null
        and property_value is not null
)

select * from final
