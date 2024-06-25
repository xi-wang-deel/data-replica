--int_zendesk_support_deel__slas.sql

{{ config(
    materialized = 'table',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with slas as (
    select *
    from {{ ref('base_zendesk_support_deel__slas') }}
),

assignees as (
    select *
    from {{ ref('base_zendesk_support_deel__tickets_field_history') }}
    where field_name = 'assignee_id'
),

final as (

    select

    -- IDs
        slas.unique_key,
        slas.ticket_id,
        slas.instance_id,
        breach_assignee.field_value_raw::string as sla_breach_assignee_id,


        -- Strings
        slas.metric,
        slas.sla_name,
        breach_assignee.field_value as sla_breach_assignee_name,

        -- Numerics
        slas.sla_target_in_minutes,
        slas.calendar_minutes_used_to_fullfill_sla,
        slas.business_minutes_used_to_fulfill_sla,

        -- Booleans


        -- Dates


        -- Timestamps
        slas.sla_applied_at,
        slas.sla_fullfilled_at,
        slas.sla_breached_at,
        slas.last_status_update_at

    -- Semi-structured data


    from
        slas

        left join assignees as breach_assignee
            on
                slas.ticket_id = breach_assignee.ticket_id
                and slas.sla_breached_at >= breach_assignee.field_updated_at

    -- qualify clause to get the latest assignee just before the sla breach time
    -- without this clause, we'd have multiple rows where the assignee changes between breaches
    qualify
        row_number() over (partition by slas.unique_key order by breach_assignee.field_updated_at desc) = 1
)

select *
from
    final
