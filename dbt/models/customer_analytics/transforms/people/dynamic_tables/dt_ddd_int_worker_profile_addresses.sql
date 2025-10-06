-- dt_ddd_int_worker_profile_addresses.sql

{%- set config_params = dynamic_table_config(
    schema_name='int_ddd_people',
    tags_list=['ddd_dynamic', 'worker_change_logs'],
    target_lag_value='downstream'
) -%}

{{ config(**config_params) }}

--- Get records with changed addresses
with changed_address_records as (
    select
        worker_profile_id,
        organization_id,
        source_system_timestamp,
        personal['addresses'] as addresses
    from {{ ref('dt_ddd_int_worker_profile_changes') }}
    qualify row_number() over (
        partition by
            worker_profile_id,
            sha2(personal['addresses']::string, 256)
        order by source_system_timestamp
    ) = 1
),

-- Flatten to address level (one row per address per timestamp)
flattened_addresses as (
    select
        worker_profile_id,
        organization_id,
        source_system_timestamp,
        a.index as address_index,
        a.value['type']::string as address_type,
        a.value['id']::string as address_id,
        a.value['city']::string as city,
        a.value['country']::string as country,
        a.value['state']::string as state,
        a.value['street']::string as street,
        a.value['zip']::string as zip
    from
        changed_address_records,
        lateral flatten(input => addresses) as a
),

-- Home Address Fields
home_city_changes as (
    select
        worker_profile_id,
        organization_id,
        'Home Address' as category,
        'City' as field_name,
        city as value,
        source_system_timestamp
    from flattened_addresses
    where address_type = 'HOME'
),

home_country_changes as (
    select
        worker_profile_id,
        organization_id,
        'Home Address' as category,
        'Country' as field_name,
        country as value,
        source_system_timestamp
    from flattened_addresses
    where address_type = 'HOME'
),

home_state_changes as (
    select
        worker_profile_id,
        organization_id,
        'Home Address' as category,
        'State' as field_name,
        state as value,
        source_system_timestamp
    from flattened_addresses
    where address_type = 'HOME'
),

home_street_changes as (
    select
        worker_profile_id,
        organization_id,
        'Home Address' as category,
        'Street' as field_name,
        street as value,
        source_system_timestamp
    from flattened_addresses
    where address_type = 'HOME'
),

home_zip_changes as (
    select
        worker_profile_id,
        organization_id,
        'Home Address' as category,
        'Zip' as field_name,
        zip as value,
        source_system_timestamp
    from flattened_addresses
    where address_type = 'HOME'
),

-- Postal Address Fields
postal_city_changes as (
    select
        worker_profile_id,
        organization_id,
        'Postal Address' as category,
        'City' as field_name,
        city as value,
        source_system_timestamp
    from flattened_addresses
    where address_type = 'POSTAL'
),

postal_country_changes as (
    select
        worker_profile_id,
        organization_id,
        'Postal Address' as category,
        'Country' as field_name,
        country as value,
        source_system_timestamp
    from flattened_addresses
    where address_type = 'POSTAL'
),

postal_state_changes as (
    select
        worker_profile_id,
        organization_id,
        'Postal Address' as category,
        'State' as field_name,
        state as value,
        source_system_timestamp
    from flattened_addresses
    where address_type = 'POSTAL'
),

postal_street_changes as (
    select
        worker_profile_id,
        organization_id,
        'Postal Address' as category,
        'Street' as field_name,
        street as value,
        source_system_timestamp
    from flattened_addresses
    where address_type = 'POSTAL'
),

postal_zip_changes as (
    select
        worker_profile_id,
        organization_id,
        'Postal Address' as category,
        'Zip' as field_name,
        zip as value,
        source_system_timestamp
    from flattened_addresses
    where address_type = 'POSTAL'
),

-- Combine all address changes
all_address_changes as (
    select * from home_city_changes
    union all
    select * from home_country_changes
    union all
    select * from home_state_changes
    union all
    select * from home_street_changes
    union all
    select * from home_zip_changes
    union all
    select * from postal_city_changes
    union all
    select * from postal_country_changes
    union all
    select * from postal_state_changes
    union all
    select * from postal_street_changes
    union all
    select * from postal_zip_changes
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
            partition by worker_profile_id, category, field_name
            order by source_system_timestamp
        ) as old_value,
        source_system_timestamp
    from all_address_changes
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
