-- stg_deel_ops_workbench__custom_field_configurations_live.sql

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
        id as custom_field_configuration_id,
        task_configuration_id,

        -- Strings
        name as custom_field_name,
        type as custom_field_type,
        mandatory_level,
        reference,
        redirect_to_url,

        -- Numerics
        -- Booleans
        is_editable,
        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        flow_published_at::timestamp_tz as _fivetran_synced,

        -- Semi-structured data
        parse_json(dropdown_values::varchar) as dropdown_values
    from {{ source('deel_ops_workbench_stream', 'custom_field_configurations_live') }}
    where "_meta/op" != 'd'
)

select *
from final
