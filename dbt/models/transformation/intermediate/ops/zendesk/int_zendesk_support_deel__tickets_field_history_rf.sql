-- int_zendesk_support_deel__tickets_field_history_rf.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['zendesk_support']
) }}

with ticket_field_history as (
    select
        *,
        -- create column for each group_id, assignee_id and status to be used in window calculations (not used further downstream)
        -- the reason for this is to make sure that updates that happen AT THE SAME TIME all have the correct group, user and status assigned
        -- if the field value is null, the group has been unassigned but we still want to capture this in the fields below so we set to a 'null' string to indicate that the value changed but was set to empty
        iff(field_name = 'group_id', coalesce(field_value_raw, 'null'), null) as group_id,
        iff(field_name = 'assignee_id', coalesce(field_value_raw, 'null'), null) as assignee_id,
        iff(field_name = 'status', coalesce(field_value_raw, 'null'), null) as status,
        iff(field_name = 'group_id', coalesce(field_value, 'null'), null) as group_name,
        iff(field_name = 'assignee_id', coalesce(field_value, 'null'), null) as assignee_name,
        last_value(group_id ignore nulls)
            over (partition by ticket_id order by field_updated_at asc, group_id asc rows between unbounded preceding and current row)
            as assigned_group_id,
        last_value(assignee_id ignore nulls)
            over (partition by ticket_id order by field_updated_at asc, assignee_id asc rows between unbounded preceding and current row)
            as assigned_user_id,
        last_value(group_name ignore nulls)
            over (partition by ticket_id order by field_updated_at asc, group_id asc rows between unbounded preceding and current row)
            as assigned_group_name,
        last_value(assignee_name ignore nulls)
            over (partition by ticket_id order by field_updated_at asc, assignee_id asc rows between unbounded preceding and current row)
            as assigned_user_name,
        last_value(status ignore nulls)
            over (partition by ticket_id order by field_updated_at asc, status asc rows between unbounded preceding and current row)
            as ticket_status,
        lead(field_updated_at)
            over (partition by ticket_id, field_name order by field_updated_at asc) as field_value_valid_to,
        rank() over (partition by ticket_id, field_name order by field_updated_at asc) as field_sequence_order_asc,
        rank() over (partition by ticket_id, field_name order by field_updated_at desc) as field_sequence_order_desc,
        lag(field_value) ignore nulls over (partition by ticket_id, field_name order by field_updated_at asc) as previous_field_value
    from {{ ref('base_zendesk_support_deel__tickets_field_history') }}
),

groups as (
    select *
    from {{ ref('stg_zendesk_support_deel__groups') }}
),

final as (
    select
        --IDs
        ticket_field_history.ticket_id,
        ticket_field_history.user_id,
        ticket_field_history.tickets_field_history_unique_id,
        nullif(ticket_field_history.assigned_user_id, 'null') as assigned_user_id,
        nullif(ticket_field_history.assigned_group_id, 'null') as assigned_group_id,

        -- Strings
        ticket_field_history.field_name_raw,
        ticket_field_history.field_name,
        ticket_field_history.field_value_raw,
        ticket_field_history.field_value,
        ticket_field_history.updated_by_user_name,
        ticket_field_history.updated_by_user_role,
        nullif(ticket_field_history.assigned_user_name, 'null') as assigned_user_name,
        nullif(ticket_field_history.assigned_group_name, 'null') as assigned_group_name,
        groups.group_category as assigned_group_category,
        groups.group_subcategory as assigned_group_subcategory,
        nullif(ticket_field_history.ticket_status, 'null') as ticket_status,
        ticket_field_history.previous_field_value,

        --Numerics
        ticket_field_history.field_sequence_order_asc,
        ticket_field_history.field_sequence_order_desc,

        --Booleans
        iff(ticket_field_history.field_value_valid_to is null, true, false) as is_update_active,
        iff(ticket_field_history.field_sequence_order_asc = 1, true, false) as is_field_first_activity,
        iff(ticket_field_history.field_sequence_order_desc = 1, true, false) as is_field_last_activity,
        ticket_field_history.is_updated_by_automation_user,

        --Timestamp
        ticket_field_history.field_updated_at,
        ticket_field_history.field_value_valid_to

    from
        ticket_field_history

        left join groups
            on
                nullif(ticket_field_history.assigned_group_id, 'null') = groups.group_id

)

select *
from final
