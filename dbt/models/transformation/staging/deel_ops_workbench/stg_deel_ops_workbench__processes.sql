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
        'https://admin.deel.network/ops-workbench-processes/' || process_id as process_url,
        country as process_country,

        -- numerics
        -- booleans
        process_status in ('completed', 'closed') as is_process_completed,
        coalesce(
            iff(is_process_completed = true, updated_at, null),
            current_timestamp
        ) > estimated_due_date as is_process_sla_breached,

        -- timestamps
        started_at::timestamp_tz as process_started_at,
        estimated_due_date::timestamp_tz as process_estimated_due_at,
        iff(is_process_completed = true, updated_at::timestamp_tz, null) as process_completed_at, -- updated_at is taken as proxy
        created_at::timestamp_tz as process_created_at,
        updated_at::timestamp_tz as process_updated_at,
        flow_published_at::timestamp_tz as fivetran_synced_at
        -- Semi-structured data
    from {{ source('deel_ops_workbench_stream', 'processes') }}
    where "_meta/op" != 'd'
)

select *
from final
