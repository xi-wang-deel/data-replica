-- stg_gainsight_deel__cs_task.sql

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
        gsid as task_id,
        cta_id,
        created_by_id as gs_creator_id,
        playbook_task_id,
        priority_id,
        parent_id,
        type_id,
        company_id as gs_company_id,
        status_id,
        playbook_id,

        -- Strings
        source,
        name as task_name,
        close_source,
        description,
        entity_type,
        over_due_type,

        -- Numbers
        days_past_due_date,
        display_order,

        -- Booleans
        created_date::date = current_date() as is_created,
        is_closed = false as is_open,
        due_date::date = current_date() and is_closed = false as is_due,
        due_date::date < current_date() and is_closed = false as is_overdue,
        is_closed,

        -- Dates
        start_date::date as start_date,
        due_date::date as due_date,
        original_due_date::date as original_due_date,
        created_date::date as created_date,

        -- Timestamps
        modified_date as updated_at,
        created_date as created_at,
        _fivetran_synced,

        -- IDs
        dependency_meta,
        dyna_metadata

    from {{ ref('base_gainsight_deel__cs_task') }} -- we utilize a base file here to join to API Deletion data
    where _fivetran_deleted = false
)

select *
from final
