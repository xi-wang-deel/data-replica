-- legalpad_sales_calls.sql

{{
  config(
    materialized = 'table',
    schema = 'sales_legalpad',
    unique_key = 'event_id',
    tags = ['legalpad']
  )
}}


with events_joined_to_related as (
    select
        e.event_id,
        e.who_id,
        e.contact_id,
        e.lead_id,
        case
            when c.name is null then l.name
            when c.name is not null then c.name
        end as attendee_name,
        a.account_name,
        l.state as lead_state,
        l.status as lead_status,
        coalesce(l.lead_score,l.lead_score_for_eb_2) as lead_score_composite,
        l.is_converted as lead_is_converted,
        l.converted_date as lead_converted_date,
        e.account_id,
        e.what_id,
        e.owner_id,
        u.name as event_owner_name,
        e.subject,
        e.activity_date,
        e.created_date,
        e.start_date_time,
        e.end_date_time,
        e.booked_by,
        e.cp_confirmed,
        e.cp_no_show,
        e.cp_canceled,
        e.cp_rescheduled,
        e.cp_response_status,
        e.cp_router_name,
        e.cp_queue_name,
        e.cp_meeting_type,
        e.cp_booked_by_prospect,
        e.call_outcome
    from
        {{ ref("stg_salesforce_legalpad__event") }} as e
        left join {{ ref("stg_salesforce_legalpad__user") }} as u
            on u.user_id = e.owner_id
        left join {{ ref("stg_salesforce_legalpad__contact") }} as c
            on c.contact_id = e.contact_id
        left join {{ ref("stg_salesforce_legalpad__lead") }} as l
            on l.lead_id = e.lead_id
        left join {{ ref("stg_salesforce_legalpad__account") }} as a
            on a.account_id = e.account_id
),

filter_to_sales_calls as (
    select
        *
    from
        events_joined_to_related
    where
        cp_meeting_type not in ('My Meeting', 'Customer Onboarding Kickoff', '')
        and event_owner_name in {{ var("sales_team") }}
        and who_id is not null
)

select *
from filter_to_sales_calls