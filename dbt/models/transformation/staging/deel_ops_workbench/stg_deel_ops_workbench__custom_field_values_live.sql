-- stg_deel_ops_workbench__custom_field_values_live.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_ops_workbench',
    tags = ['workbench_live']
  )
}}

with final as (
    select
        -- IDs
        id as custom_value_id,
        custom_field_configuration_id,
        task_id,

        -- Strings
        coalesce(value::text, to_decimal(amount_value, 38, 2)::text, parse_json(dropdown_multi_select_value::varchar)::text, date_value::text)
            as custom_value,
        -- Numerics
        -- Booleans
        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        flow_published_at::timestamp_tz as _fivetran_synced,

        -- Semi-structured data
        parse_json(replacements::varchar) as replacements
    from {{ source('deel_ops_workbench_stream', 'custom_field_values_live') }}
    where "_meta/op" != 'd'
)

select *
from final
