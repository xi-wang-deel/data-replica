-- dt_ddd_int_changelogs.sql

{%- set config_params = dynamic_table_config(
    schema_name='int_ddd_people',
    tags_list=['ddd_dynamic', 'worker_change_logs'],
    target_lag_value='downstream'
) -%}

{{ config(**config_params) }}

with base as (
    select
        wp.transaction_id,
        wp.worker_profile_id,
        wp.source_system_timestamp as changed_at,
        cr.reason as change_reason,
        cr.reason_description as change_reason_description,
        wp.changed_array,
        wp.before as ca_before,
        wp.after as ca_after,
    from {{ ref('stg_ddd_l2__worker_profile') }} as wp
        left join {{ ref('stg_ddd_l2__change_reason_add') }} as cr
            on wp.transaction_id = cr.transaction_id
    where
        array_size(wp.changed_array) > 0
        and wp.action_type = 'update'
),

flattened_changes as (
    select
        base.worker_profile_id,
        base.changed_at,
        base.change_reason,
        base.change_reason_description,
        f.value::text as changed_key,
        split(changed_key, '[')[0]::varchar as change_category,
        get_path(base.ca_before, changed_key) as before,
        get_path(base.ca_after, changed_key) as after,
        array_size(after) as size
    from base,
        lateral flatten(input => base.changed_array) as f
    where true
    -- invalid keys, ignored at the moment. regexp function does not work properly here
    and (not startswith(changed_key, '3'))
    and (not startswith(changed_key, '4'))
    and (not startswith(changed_key, '5'))
    and (not startswith(changed_key, '7'))
    and (not startswith(changed_key, '8'))
    and (not startswith(changed_key, '9'))

),

-- First level recursion: iterate through each element in the "after" array,
-- only for records where after is an array with a size of at least 1
array_elements as (
    select
        worker_profile_id,
        changed_at,
        change_reason,
        change_reason_description,
        change_category,
        changed_key,
        before,
        after,
        size,
        0 as array_index
    from flattened_changes
    where size > 0

    union all

    select
        worker_profile_id,
        changed_at,
        change_reason,
        change_reason_description,
        change_category,
        changed_key,
        before,
        after,
        size,
        array_index + 1 as array_index
    from array_elements
    where
        size > 0
        and array_index < size - 1
),

-- Prepare data for the second level of recursion
array_element_keys as (
    select
        worker_profile_id,
        changed_at,
        change_reason,
        change_reason_description,
        change_category,
        changed_key,
        array_index,
        before[array_index] as json_object_before,
        after[array_index] as json_object_after,
        object_keys(after[array_index]) as keys
    from array_elements
),

-- Second level recursion: iterate through each key in each array element
key_values as (
    select
        worker_profile_id,
        changed_at,
        change_reason,
        change_reason_description,
        change_category,
        changed_key,
        array_index,
        json_object_before,
        json_object_after,
        keys,
        0 as key_index
    from array_element_keys

    union all

    select
        worker_profile_id,
        changed_at,
        change_reason,
        change_reason_description,
        change_category,
        changed_key,
        array_index,
        json_object_before,
        json_object_after,
        keys,
        key_index + 1 as key_index
    from key_values
    where key_index < array_size(keys) - 1
),

-- Special handling for custom fields to extract name-value pairs
custom_fields_processed as (
    select
        worker_profile_id,
        changed_at,
        change_reason,
        change_reason_description,
        change_category,
        changed_key,
        array_index,
        get(json_object_after, 'name')::string as field_name,
        get(json_object_before, 'value')::string as changed_from,
        get(json_object_after, 'value')::string as changed_to,
        typeof(get(json_object_after, keys[key_index])) as value_type
    from key_values
    where changed_key = 'personal.customFields'
),

-- Regular processing for all other fields
regular_fields_processed as (
    select
        worker_profile_id,
        changed_at,
        change_reason,
        change_reason_description,
        change_category,
        changed_key,
        array_index,
        keys[key_index] as field_name,
        get(json_object_before, keys[key_index]) as changed_from,
        get(json_object_after, keys[key_index]) as changed_to,
        typeof(get(json_object_after, keys[key_index])) as value_type
    from key_values
    where changed_key != 'personal.customFields'
),

unioned as (
-- Combine both result sets
    select
        worker_profile_id as employee_id,
        changed_at,
        change_category as category,
        changed_key,
        array_index,
        field_name,
        changed_from,
        changed_to,
        value_type,
        change_reason as modification_reason,
        change_reason_description as additional_details
    from custom_fields_processed

    union all

    select
        worker_profile_id as employee_id,
        changed_at,
        change_category as category,
        changed_key,
        array_index,
        field_name,
        changed_from,
        changed_to,
        value_type,
        change_reason as modification_reason,
        change_reason_description as additional_details
    from regular_fields_processed

    union all

    select
        worker_profile_id as employee_id,
        changed_at,
        change_category as category,
        changed_key,
        null as array_index,
        changed_key as field_name,
        before as changed_from,
        after as changed_to,
        typeof(after) as value_type,
        change_reason as modification_reason,
        change_reason_description as additional_details
    from flattened_changes
    where size is null
),

final as (
    select
        unioned.employee_id,
        concat(hp.first_name, ' ', hp.last_name) as worker_full_name,
        unioned.changed_at,
        unioned.category,
        unioned.changed_key,
        unioned.array_index,
        unioned.field_name,
        unioned.changed_from,
        unioned.changed_to,
        unioned.value_type,
        unioned.modification_reason,
        unioned.additional_details
    from unioned
        left join {{ ref('int_hris_profiles') }} as hp
            on unioned.employee_id = hp.hris_profile_oid
    where
        -- exclude ID fields
        unioned.field_name not in ('id', 'externalId', 'relationTypeId', 'hrisProfileId', 'workerId', 'teamId', 'roleId')
        and coalesce(unioned.changed_from::varchar, '') != coalesce(unioned.changed_to::varchar, '')
)

select *
from final
