-- stg_model.sql

{{ config(
    materialized = "view",
    schema = "deel_public",
    tags = ["hourly", "transform"]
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
        _fivetran_synced,

        -- Semi-structured data
        input_schema,
        output_schema

    from {{ source('deel_public', 'hris_workflow_action_types') }}
    where _fivetran_deleted = false
)

select *
from final
