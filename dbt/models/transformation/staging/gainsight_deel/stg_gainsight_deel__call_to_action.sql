-- stg_gainsight_deel__call_to_action.sql

{{
  config(
    materialized = 'view',
    schema = 'gainsight_deel',
    tags = ['gainsight']
  )
}}

with final as (
    select
        -- IDs
        gsid as cta_id,
        created_by_id as gs_creator_id,
        cta_group_id as success_plan_id,
        reason_id,
        type_id,
        status_id,
        owner_id as gs_owner_id,
        priority_id,
        company_id as gs_company_id,
        ticket_id_gc as ticket_id,

        -- Strings
        comments,
        over_due_type,
        name as cta_name,
        'https://deel.eu.gainsightcloud.com/v1/ui/cockpit#/list/cta/' || cta_id as cta_url,
        escalation_rejection_reason_gc as escalation_rejection_reason,

        -- Numbers
        days_past_due_date,
        age,

        -- Booleans
        created_date::date = current_date() as is_created,
        is_closed = false as is_open,
        due_date::date = current_date() and is_closed = false as is_due,
        due_date::date < current_date() and is_closed = false as is_overdue,
        is_closed,

        -- Dates
        created_date::date as created_date,
        due_date::date as due_date,
        original_due_date::date as original_due_date,
        closed_date::date as closed_date,

        -- Timestamps
        created_date as created_at,
        modified_date as updated_at,
        coalesce(closed_date_time, closed_date) as closed_at,
        _fivetran_synced


    from {{ ref('base_gainsight_deel__call_to_action') }} -- we utilize a base file here to join to API Deletion data
    where _fivetran_deleted = false
)

select *
from final
