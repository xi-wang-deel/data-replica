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
        created_by_id as creator_id,
        cta_group_id as success_plan_id,
        reason_id,
        type_id,
        status_id,
        owner_id,
        priority_id,
        company_id,

        -- Strings
        comments,
        over_due_type,
        name as cta_name,

        -- Numbers
        days_past_due_date,
        age,

        -- Booleans
        is_overdue,
        is_closed,

        -- Dates
        created_date::date as created_date,
        due_date::date as due_date,
        original_due_date::date as original_due_date,
        closed_date::date as closed_date,

        -- Timestamps
        created_date as created_at,
        modified_date as updated_at,
        _fivetran_synced


    from {{ source('gainsight_customer_success', 'call_to_action') }}
    where _fivetran_deleted = false
)

select *
from final
