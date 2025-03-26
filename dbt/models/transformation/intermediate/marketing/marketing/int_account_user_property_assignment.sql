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

events_ordered as (
    select
        *,
        row_number() over (partition by account_user_id order by event_at) as row_num
    from events_scored
),

recursive_scoring AS (
    -- Base case: first row for each user
    select
        *,
        -- if the first row >= threshold, display the threshold and mark as reset; otherwise simply accumulate
        iff(event_score >= {{ marketing_qualified_score_threshold }}, {{ marketing_qualified_score_threshold }}, event_score) as score_since_reset,
        -- reset_flag indicates that this row triggered a reset
        iff(event_score >= {{ marketing_qualified_score_threshold }}, 1, 0) as reset_flag,
        -- initialize reset_group
        1 AS reset_group
    from events_ordered
    where row_num = 1

    union all

    -- Recursive step: process subsequent rows
    select
        eo.*,
        -- if the previous row was a reset use 0 as the starting accumulator; otherwise continue with the previous row's accumulated score
        case
            when (iff(rs.reset_flag = 1, 0, rs.score_since_reset) + eo.event_score) >= {{ marketing_qualified_score_threshold }}
                then {{ marketing_qualified_score_threshold }}
            else (iff(rs.reset_flag = 1, 0, rs.score_since_reset) + eo.event_score)
        end as score_since_reset,

        case
            when (iff(rs.reset_flag = 1, 0, rs.score_since_reset) + eo.event_score) >= {{ marketing_qualified_score_threshold }}
                then 1
            else 0
        end as reset_flag,
        -- if the parent row triggered a reset, *this* row starts a new group; otherwise stay in the parent's group
        iff(rs.reset_flag = 1, rs.reset_group + 1, rs.reset_group) as reset_group
    from recursive_scoring as rs
        inner join events_ordered as eo
            on rs.account_user_id = eo.account_user_id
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
            over (partition by account_user_id, reset_group order by event_at)
            as reset_group_last_marketing_qualified_reason,
        -- currently only property is marketing_qualified reason
        iff(reset_flag = 1, 'marketing_qualified_reason', null) as property,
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
