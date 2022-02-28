{{ config(
    materialized = "incremental",
    schema = "playvox",
    tags = ["playxov_api_evaluations"],
    unique_key = "custom_field_key",
    on_schema_change = "append_new_columns"
) }}

select
    _id as custom_field_id,
    evaluation_id,
    section_id,
    nullif(value, '') as value,
    current_timestamp as db_updated_at,
    {{ dbt_utils.surrogate_key(['custom_field_id', 'evaluation_id', 'section_id']) }} as custom_field_key
from
    {{ source('api', 'playvox_custom_fields') }}