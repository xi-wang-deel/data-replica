-- stg_deel_public__hris_trigger_types.sql

{{ config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'trigger_type_id',
    tags = ['hourly', 'hris_triggers']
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
        _record_merged_at::timestamp_tz as _fivetran_synced,

        -- Semi-structured data
        null::variant as schema

    from {{ source('deel_public_stream', 'hris_trigger_types') }}
    where "_meta/op" != 'd'
)

select *
from final
