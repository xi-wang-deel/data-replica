-- stg_deel_public__hris_workflow_steps.sql

{{ config(
    materialized = "view",
    schema = "deel_public",
    tags = ["hourly", "transform"]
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
        _fivetran_synced,

        -- Semi-structured data
        payload

    from {{ source('deel_public', 'hris_workflow_steps') }}
    where _fivetran_deleted = false
)

select *
from final
