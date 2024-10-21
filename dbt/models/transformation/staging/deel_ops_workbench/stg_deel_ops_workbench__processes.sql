-- stg_deel_ops_workbench__processes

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
        id as process_id,
        process_template_id,
        team_id as ops_team_id,
        owner_id as ops_owner_user_id,
        started_by as started_ops_user_id,
        organization_id::string as organization_id,
        worker_hris_profile_id::string as worker_hris_profile_id,

        -- strings
        name as process_name,
        internal_description as process_internal_description,
        external_description as process_external_description,
        lower(status) as process_status,
        country as process_country,

        -- numerics
        -- booleans
        -- timestamps
        started_at as process_started_at,
        estimated_due_date as process_estimated_due_at,
        created_at as process_created_at,
        updated_at as process_updated_at,
        _fivetran_synced as fivetran_synced_at
        -- Semi-structured data
    from {{ source('deel_ops_workbench', 'processes') }}
    where _fivetran_deleted = false
)

select *
from final
