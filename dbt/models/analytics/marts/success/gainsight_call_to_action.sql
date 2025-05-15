-- gainsight_call_to_action.sql

{{
  config(
    materialized = 'view',
    schema = 'customer_success',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ['gainsight']
  )
}}

with call_to_action as (
    select *
    from {{ ref('int_gainsight_call_to_action') }}
),

final as (
    select
        -- IDs
        cta_id,
        success_plan_id,
        sf_owner_id,
        organization_id,
        ticket_id,

        -- Strings
        comments,
        over_due_type,
        cta_name,
        cta_reason,
        cta_type,
        cta_priority,
        cta_status,
        cta_url,
        escalation_rejection_reason,

        -- Numbers
        days_past_due_date,
        age,

        -- Booleans
        is_created,
        is_open,
        is_due,
        is_overdue,
        is_closed,

        -- Dates
        created_date,
        due_date,
        original_due_date,
        closed_date,

        -- Timestamps
        created_at,
        updated_at

    from call_to_action
)

select *
from final
