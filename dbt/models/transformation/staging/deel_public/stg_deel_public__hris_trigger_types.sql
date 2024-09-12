-- stg_deel_public__hris_trigger_types.sql

{{ config(
    materialized = "view",
    schema = "deel_public",
    unique_key = "trigger_type_id",
    tags = ["hourly", "hris_triggers"]
) }}

with final as (
    select
        -- IDs
        id as trigger_type_id,
        oid as trigger_type_oid,
        ordinal,

        -- Strings
        name,
        icon,
        description,
        firing_rule,
        display_name,
        parameters,
        parameter_schema,

        -- Timestamps
        _fivetran_synced,

        -- Semi-structured data
        schema

    from {{ source('deel_public', 'hris_trigger_types') }}
    where _fivetran_deleted = false
)

select *
from final
