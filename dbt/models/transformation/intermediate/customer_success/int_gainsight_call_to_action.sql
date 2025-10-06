-- int_gainsight_call_to_action.sql

{{
  config(
    materialized = 'table',
    schema = 'customer_success',
    tags = ['gainsight']
  )
}}

with call_to_action as (
    select *
    from {{ ref('stg_gainsight_deel__call_to_action') }}
),

cta_picklist as (
    select *
    from {{ ref('stg_gainsight_deel__da_picklist') }}
    where category like 'cta_%'
),

gs_user as (
    select
        gs_user_id,
        sf_user_id,
        email as user_email
    from {{ ref('stg_gainsight_deel__user') }}
),

gs_company as (
    select
        gs_company_id,
        sf_account_id,
        organization_id
    from {{ ref('stg_gainsight_deel__company') }}
),

final as (
    select
        -- IDs
        cta.cta_id,
        cta.success_plan_id,
        cta.reason_id,
        cta.type_id,
        cta.status_id,
        cta.gs_owner_id,
        gs_user.sf_user_id as sf_owner_id,
        gs_user.user_email as owner_email,
        cta.priority_id,
        cta.gs_company_id,
        gs_company.sf_account_id,
        gs_company.organization_id,
        cta.ticket_id,

        -- Strings
        cta.comments,
        cta.over_due_type,
        cta.cta_name,
        cta_reason.picklist_name as cta_reason,
        cta_type.picklist_name as cta_type,
        cta_priority.picklist_name as cta_priority,
        cta_status.picklist_name as cta_status,
        cta.cta_url,
        cta.escalation_rejection_reason,

        -- Numbers
        cta.days_past_due_date,
        cta.age,
        iff(cta.closed_date > cta.created_date, datediff(day, cta.created_date, cta.closed_date), 0) as days_to_close, --if close date is earlier than created date, define days to close = 0

        -- Booleans
        cta.is_created,
        cta.is_open,
        cta.is_due,
        cta.is_overdue,
        cta.is_closed,
        date_trunc(month, cta.created_date) = date_trunc(month, cta.closed_date) as is_same_month_created_closed,

        -- Dates
        cta.created_date,
        cta.due_date,
        cta.original_due_date,
        cta.closed_date,

        -- Timestamps
        cta.created_at,
        cta.closed_at,
        cta.updated_at,
        cta._fivetran_synced

    from
        call_to_action as cta
        left join cta_picklist as cta_status
            on cta.status_id = cta_status.picklist_id
        left join cta_picklist as cta_priority
            on cta.priority_id = cta_priority.picklist_id
        left join cta_picklist as cta_type
            on cta.type_id = cta_type.picklist_id
        left join cta_picklist as cta_reason
            on cta.reason_id = cta_reason.picklist_id
        left join gs_user as gs_user
            on cta.gs_owner_id = gs_user.gs_user_id
        left join gs_company as gs_company
            on cta.gs_company_id = gs_company.gs_company_id
)

select *
from final
