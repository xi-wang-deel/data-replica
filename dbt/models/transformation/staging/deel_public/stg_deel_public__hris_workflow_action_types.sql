-- stg_model.sql

{{ config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly', 'transform']
) }}

with final as (
    select
        -- IDs
        id as workflow_action_types_id,
        oid as workflow_action_types_oid,

        -- Strings
        name,
        description,
        display_name,

        -- Timestamps
        _record_merged_at::timestamp_tz as _fivetran_synced,

        -- Semi-structured data
        input_schema,
        output_schema

    from {{ source('deel_public_stream', 'hris_workflow_action_types') }}
    where "_meta/op" != 'd'
)

select *
from final
