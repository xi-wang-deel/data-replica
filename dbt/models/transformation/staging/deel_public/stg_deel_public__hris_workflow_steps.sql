-- stg_deel_public__hris_workflow_steps.sql

{{ config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly', 'transform']
) }}

with final as (
    select
        -- IDs
        id as workflow_steps_id,
        hris_workflow_id,
        next_step_id,
        oid as workflow_steps_oid,

        -- Numerics
        action,

        -- Booleans
        is_fully_defined,

        -- Timestamps
        _record_merged_at::timestamp_tz as _fivetran_synced,

        -- Semi-structured data
        payload

    from {{ source('deel_public_stream', 'hris_workflow_steps') }}
    where "_meta/op" != 'd'
)

select *
from final
