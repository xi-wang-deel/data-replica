-- stg_deel_public__hris_workflows.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as hris_workflow_id,
        oid,
        organization_id,
        created_by,
        modified_by,

        -- Strings
        name,
        description,
        type,

        -- Numerics

        -- Booleans
        is_active,

        -- Dates

        -- Timestamps
        last_triggered_at::timestamp_tz as last_triggered_at,
        next_trigger_at::timestamp_tz as next_trigger_at,
        modified_at::timestamp_tz as modified_at,
        created_at::timestamp_tz as created_at,
        archived_at::timestamp_tz as archived_at

        -- Semi-structured data

    from {{ source('deel_public_stream', 'hris_workflows') }}
    where "_meta/op" != 'd'
)

select *
from final
