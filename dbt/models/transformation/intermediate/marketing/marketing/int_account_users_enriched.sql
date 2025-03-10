-- int_account_users_enriched

{{ config(
   materialized = 'table',
   schema = 'marketing',
   tags = ['salesforce']
 )
}}


with account_users as (
    select * from {{ ref('int_account_users') }}
),

scores as (
    select * from {{ ref('account_user_events_scoring_snapshot') }}
),

events as (
    select * from {{ ref('int_account_user_events') }}
),

property_assignments as (
    select * from {{ ref('int_account_user_property_assignment') }}
),

events_scored as (
    select
        e.*,
        s.event_score,
        -- create event objects as stringified JSON
        to_json(
            object_construct(
                'event_at', e.event_at,
                'event_action', e.event_action,
                'event_category', e.event_category,
                'event_engagement_level', e.event_engagement_level,
                'event_label', e.event_label,
                'event_score', s.event_score
            )
        ) as event_object
    from events as e
        inner join scores as s
            on e.event_unique_key = s.unique_key
            -- get the right scores for each event given when it happened
            and e.event_at >= s.dbt_valid_from
            and e.event_at <= coalesce(s.dbt_valid_to, current_timestamp())
),

event_history as (
    select
        account_user_id,
        sum(event_score) as account_user_total_score,
        /* accumulate the user events to pass useful context to sales
           currently we can't pass JSON like object, so created as string
        */
        listagg(event_object, ', ') as account_user_event_history
    from events_scored
    group by 1
),

last_marketing_qualified_record as (
    select
        account_user_id,
        -- get last marketing_qualified Date & Reason for each user
        max(property_assigned_at) as account_user_last_marketing_qualified_at,
        max_by(property_value, property_assigned_at) as account_user_last_marketing_qualified_reason
    from property_assignments
    where property = 'marketing_qualified_reason'
    group by 1
),

final as (
    select
        au.account_user_id,
        au.contact_id,
        au.lead_id,
        au.account_id,
        lsr.account_user_last_marketing_qualified_at,
        lsr.account_user_last_marketing_qualified_reason,
        eh.account_user_total_score,
        eh.account_user_event_history
    from account_users as au
        left join event_history as eh
            on au.account_user_id = eh.account_user_id
        left join last_marketing_qualified_record as lsr
            on au.account_user_id = lsr.account_user_id
)

select * from final
