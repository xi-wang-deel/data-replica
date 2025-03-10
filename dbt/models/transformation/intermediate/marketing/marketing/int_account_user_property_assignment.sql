-- int_account_user_property_assignment

{{ config(
   materialized = 'table',
   schema = 'marketing',
   tags = ['salesforce']
 )
}}

{% set marketing_qualified_score_threshold = 100 %}

with scores as (
    select * from {{ ref('account_user_events_scoring_snapshot') }}
),

events as (
    select * from {{ ref('int_account_user_events') }}
),

events_scored as (
    select
        e.*,
        s.event_score,
        s.marketing_qualified_reason
    from events as e
        inner join scores as s
            on e.event_unique_key = s.unique_key
            -- get the right scores for each event given when it happened
            and e.event_at >= s.dbt_valid_from
            and e.event_at <= coalesce(s.dbt_valid_to, current_timestamp())
),

with_rolling_score as (
    select
        *,
        sum(event_score) over (partition by account_user_id order by event_at) as rolling_user_score
    from events_scored
),

with_reset_group as (
    select
        *,
        -- create brackets/ groups by the size of threshold to reset the accumulated score when threshold value is reached
        floor(rolling_user_score / {{ marketing_qualified_score_threshold }}) as score_reset_group,
        -- to reset every time it reaches ≥ threshold from the last time, need lag
        lag(score_reset_group, 1, 0) over (partition by account_user_id order by event_at) as prev_score_reset_group
    from with_rolling_score
)

,

property_flagged as (
    select
        *,
        -- accumulate the score for every reset group of user to ensure each instance of reaching ≥ threshold is flagged
        sum(event_score) over (partition by account_user_id, prev_score_reset_group order by event_at) as reset_group_event_score,
        -- get the last valid marketing_qualified reason of the reset group
        last_value(marketing_qualified_reason ignore nulls)
            over (partition by account_user_id, prev_score_reset_group order by event_at)
            as reset_group_last_marketing_qualified_reason,
        -- currently only property is marketing_qualified reason
        iff(reset_group_event_score >= {{ marketing_qualified_score_threshold }}, 'marketing_qualified_reason', null) as property
    from with_reset_group
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['account_user_id', 'event_at', 'property']) }} as unique_key,
        account_user_id,
        property,
        event_at as property_assigned_at,
        -- if the last event doesn't have a direct associated marketing_qualified reason, fallback to the last of the reset group
        coalesce(marketing_qualified_reason, reset_group_last_marketing_qualified_reason) as property_value
    from property_flagged
    -- only records with property assignments
    where
        property is not null
        and property_value is not null
)

select * from final
