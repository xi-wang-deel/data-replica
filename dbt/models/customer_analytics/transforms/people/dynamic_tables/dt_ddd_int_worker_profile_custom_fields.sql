-- dt_ddd_int_worker_profile_custom_fields.sql

{%- set config_params = dynamic_table_config(
    schema_name='int_ddd_people',
    tags_list=['ddd_dynamic', 'worker_change_logs'],
    target_lag_value='downstream'
) -%}

{{ config(**config_params) }}

-- Get records with changed customFields specifically
with changed_custom_fields_records as (
    select
        worker_profile_id,
        organization_id,
        source_system_timestamp,
        personal['customFields'] as custom_fields -- Extract only customFields
    from {{ ref('dt_ddd_int_worker_profile_changes') }}
    qualify row_number() over (
        partition by
            worker_profile_id,
            sha2(personal['customFields']::string, 256) -- Hash only customFields
        order by source_system_timestamp
    ) = 1
),

-- Flatten custom fields directly
flattened_custom_fields as (
    select
        worker_profile_id,
        organization_id,
        source_system_timestamp,
        f.value:id::string as custom_field_id,
        f.value:name::string as custom_field_name,
        f.value:value::string as custom_field_value
    from
        changed_custom_fields_records,
        lateral flatten(input => custom_fields) as f
),

-- Track changes for each custom field
custom_field_changes as (
    select
        worker_profile_id,
        organization_id,
        'Personal Custom Fields' as category,
        custom_field_name as field_name,
        custom_field_value as value,
        source_system_timestamp
    from flattened_custom_fields
),

-- Add previous values with LAG
with_previous_values as (
    select
        worker_profile_id,
        organization_id,
        category,
        field_name,
        value as new_value,
        lag(value) over (
            partition by worker_profile_id, field_name
            order by source_system_timestamp
        ) as old_value,
        source_system_timestamp
    from custom_field_changes
)

-- Final output with only changed fields
select
    worker_profile_id,
    organization_id,
    category,
    field_name,
    old_value,
    new_value,
    source_system_timestamp as changed_at
from with_previous_values
where
    (old_value is null and new_value is not null)
    or (old_value is not null and new_value is null)
    or (old_value != new_value)
