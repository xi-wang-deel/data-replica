-- stg_deel_form_builder__form_elements.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_form_builder',
    unique_key = 'form_element_id',
    tags = ['hourly','test-tag']
  )
}}

with final as (
    select
        -- IDs
        id as form_element_id,
        form_revision_id,


        -- Strings
        title,
        helper,
        required,
        position,
        node_type,
        preset_type,
        multi_selection,
        data_binding,
        currency,
        min_value,
        max_value,
        number_type,
        is_range,
        date_limitation,
        min_length,
        max_length,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        flow_published_at::timestamp_tz as _fivetran_synced
        -- Semi-structured data

    from {{ source('deel_form_builder_stream', 'form_elements') }}
    where
        "_meta/op" != 'd'
)

select *
from final
