-- gainsight_call_to_action.sql

{{
  config(
    materialized = 'table',
    schema = 'success',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ['gainsight'],
    persist_docs = {'relation': true, 'columns': true}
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

final as (
    select
        -- IDs
        cta.cta_id,
        cta.creator_id,
        cta.success_plan_id,
        cta.reason_id,
        cta.type_id,
        cta.status_id,
        cta.owner_id,
        cta.priority_id,
        cta.company_id,

        -- Strings
        cta.comments,
        cta.over_due_type,
        cta.cta_name,
        cta_reason.picklist_name as cta_reason,
        cta_type.picklist_name as cta_type,
        cta_priority.picklist_name as cta_priority,
        cta_status.picklist_name as cta_status,
        'https://deel.eu.gainsightcloud.com/v1/ui/cockpit#/list/cta/' || cta.cta_id as cta_gsid_url,

        -- Numbers
        cta.days_past_due_date,
        cta.age,

        -- Booleans
        cta.is_overdue,
        cta.is_closed,

        -- Dates
        cta.created_date,
        cta.due_date,
        cta.original_due_date,
        cta.closed_date,

        -- Timestamps
        cta.created_at,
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
)

select *
from final
