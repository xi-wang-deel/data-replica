-- stg_google_sheets_deel__gsheet_ops_workbench_tasks

{{
  config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        process_id as process_id,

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

        -- Timestamps
        _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('google_sheets', 'gsheet_ops_workbench_tasks') }}
)

select *
from final
