-- stg_google_sheets_deel__gsheet_ops_workbench_tasks

{{
  config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['hourly'],
    enabled = false
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        process_id::number as process_id,

        -- Strings
        task_type_name,
        cleaned_process as cleaned_process_name,
        workbench_team_name,
        task_type_comparison,
        operational_unit,

        -- Numerics

        -- Booleans
        assignee_required as is_assignee_required,

        -- Dates
        coalesce(nullif(activated_at, ''), '1970-01-01')::timestamp as activated_at, -- if no activated timestamp given, default to earliest possible date
        coalesce(nullif(deactivated_at, ''), '9099-12-31')::timestamp as deactivated_at, -- if no deactivate timestamp given, default to latest possible

        -- Timestamps
        inserted_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('google_sheets_inhouse_ingestion', 'gsheet_ops_workbench_tasks') }}
)

select *
from final
