-- stg_deel_dos__change_request_objects.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_dos',
    unique_key = 'change_request_object_id',
    tags = ['daily', 'deel_hr']
  )
}}

with final as (
    select
        -- IDs
        id as change_request_object_id,
        change_request_id,
        reason_id,
        object_id,

        -- Strings
        public_id_column_type,
        null::varchar as change_request_object_reason,
        type as change_request_object_type,
        operation as change_request_object_operation,
        table_name as change_request_object_table_name,
        "schema" as change_request_object_schema,
        public_id_column_name,
        status as change_request_object_status,

        -- Timestamps
        effective_time::timestamp_tz as effective_time,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced,

        -- Semi-structured data
        parse_json(json_value::varchar) as json_value,
        parse_json(old_json_value::varchar) as old_json_value


    from {{ source('deel_dos_stream', 'change_request_objects') }}
    where
        "_meta/op" != 'd'
)

select *
from final
