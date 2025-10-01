-- stg_zendesk_support_deel__tickets_field_option.sql

{{ config(
    materialized = 'table',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with ticket_field_options_base as (
    select
        tfo.value:id::number as id,
        tf.id as ticket_custom_field_id,
        tfo.value:name::varchar as name,
        tfo.value:value::varchar as value,
        tfo.value:default::varchar as default
    from {{ source('zendesk_support_stream', 'ticket_fields') }} as tf,
        lateral flatten(input => tf.custom_field_options) as tfo
    where
        tf.custom_field_options is not null
        and tf.custom_field_options != []
),

final as (
    select

        -- IDs
        tfo.ticket_custom_field_id,
        {{ dbt_utils.generate_surrogate_key(['tfo.ticket_custom_field_id','tfo.name','tfo.value']) }} as unique_key,

        -- Strings
        tfo.name,
        tfo.value,

        -- Numerics

        -- Booleans
        tfo.default as is_default

        -- Dates

        -- Timestamps

        -- Semi-structured data

    from ticket_field_options_base as tfo
)

select *
from final
