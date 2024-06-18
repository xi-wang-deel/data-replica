-- stg_deel_ops_workbench__processes.sql

    {{
      config(
        materialized = 'view',
        schema = 'deel_ops_workbench',
        tags = ['hourly']
      )
    }}

with final as (
    select
        -- IDs
        id as processes_id,
        process_template_id,
        team_id,
        owner_id,
        organization_id,
        worker_hris_profile_id,
        -- strings
        name as processes_name,
        internal_description,
        external_description,
        started_by,
        -- numerics
        -- booleans
        -- dates
        -- timestamps
        started_at,
        estimated_due_date,
        created_at,
        updated_at,
        _fivetran_synced
        -- Semi-structured data
    from
        {{ source('deel_ops_workbench', 'processes') }}
    where _fivetran_deleted = false
)

select *
from final
