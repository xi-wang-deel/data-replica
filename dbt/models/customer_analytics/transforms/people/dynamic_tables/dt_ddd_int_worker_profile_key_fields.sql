-- dt_ddd_int_worker_profile_key_fields.sql

{%- set config_params = dynamic_table_config(
    schema_name='int_ddd_people',
    tags_list=['ddd_dynamic', 'worker_change_logs'],
    target_lag_value='downstream'
) -%}

{{ config(**config_params) }}

with changed_records as (
    select
        worker_profile_id,
        organization_id,
        source_system_timestamp,

        slack_user_id,
        preferred_first_name,
        preferred_last_name,
        display_name,
        legal_first_name,
        legal_middle_name,
        legal_last_name,
        worker_status,
        hiring_type,
        preferred_full_name,
        timezone,
        work_email,
        personal_email,
        nationality_country_code,
        nationality_country_name,
        contractor_legal_entity_name,
        contractor_legal_entity_type
    from {{ ref('dt_ddd_int_worker_profile_changes') }}
    qualify row_number() over (
        partition by
            worker_profile_id,
            slack_user_id,
            preferred_first_name,
            preferred_last_name,
            display_name,
            legal_first_name,
            legal_middle_name,
            legal_last_name,
            worker_status,
            hiring_type,
            preferred_full_name,
            timezone,
            work_email,
            personal_email,
            nationality_country_code,
            nationality_country_name,
            contractor_legal_entity_name,
            contractor_legal_entity_type
        order by source_system_timestamp
    ) = 1
),

-- Personal Information fields
slack_user_id_changes as (
    select
        worker_profile_id,
        organization_id,
        'Personal Information' as category,
        'Slack User ID' as field_name,
        slack_user_id as value,
        source_system_timestamp
    from changed_records
),

preferred_first_name_changes as (
    select
        worker_profile_id,
        organization_id,
        'Personal Information' as category,
        'Preferred First Name' as field_name,
        preferred_first_name as value,
        source_system_timestamp
    from changed_records
),

preferred_last_name_changes as (
    select
        worker_profile_id,
        organization_id,
        'Personal Information' as category,
        'Preferred Last Name' as field_name,
        preferred_last_name as value,
        source_system_timestamp
    from changed_records
),

display_name_changes as (
    select
        worker_profile_id,
        organization_id,
        'Personal Information' as category,
        'Display Name' as field_name,
        display_name as value,
        source_system_timestamp
    from changed_records
),

legal_first_name_changes as (
    select
        worker_profile_id,
        organization_id,
        'Personal Information' as category,
        'Legal First Name' as field_name,
        legal_first_name as value,
        source_system_timestamp
    from changed_records
),

legal_middle_name_changes as (
    select
        worker_profile_id,
        organization_id,
        'Personal Information' as category,
        'Legal Middle Name' as field_name,
        legal_middle_name as value,
        source_system_timestamp
    from changed_records
),

legal_last_name_changes as (
    select
        worker_profile_id,
        organization_id,
        'Personal Information' as category,
        'Legal Last Name' as field_name,
        legal_last_name as value,
        source_system_timestamp
    from changed_records
),

preferred_full_name_changes as (
    select
        worker_profile_id,
        organization_id,
        'Personal Information' as category,
        'Preferred Full Name' as field_name,
        preferred_full_name as value,
        source_system_timestamp
    from changed_records
),

-- Employment Information fields
worker_status_changes as (
    select
        worker_profile_id,
        organization_id,
        'Employment Information' as category,
        'Worker Status' as field_name,
        worker_status as value,
        source_system_timestamp
    from changed_records
),

hiring_type_changes as (
    select
        worker_profile_id,
        organization_id,
        'Employment Information' as category,
        'Hiring Type' as field_name,
        hiring_type as value,
        source_system_timestamp
    from changed_records
),

contractor_legal_entity_name_changes as (
    select
        worker_profile_id,
        organization_id,
        'Employment Information' as category,
        'Contractor Legal Entity Name' as field_name,
        contractor_legal_entity_name as value,
        source_system_timestamp
    from changed_records
),

contractor_legal_entity_type_changes as (
    select
        worker_profile_id,
        organization_id,
        'Employment Information' as category,
        'Contractor Legal Entity Type' as field_name,
        contractor_legal_entity_type as value,
        source_system_timestamp
    from changed_records
),

-- Contact Information fields
timezone_changes as (
    select
        worker_profile_id,
        organization_id,
        'Contact Information' as category,
        'Timezone' as field_name,
        timezone as value,
        source_system_timestamp
    from changed_records
),

work_email_changes as (
    select
        worker_profile_id,
        organization_id,
        'Contact Information' as category,
        'Work Email' as field_name,
        work_email as value,
        source_system_timestamp
    from changed_records
),

personal_email_changes as (
    select
        worker_profile_id,
        organization_id,
        'Contact Information' as category,
        'Personal Email' as field_name,
        personal_email as value,
        source_system_timestamp
    from changed_records
),

-- Nationality Information fields
nationality_country_code_changes as (
    select
        worker_profile_id,
        organization_id,
        'Nationality Information' as category,
        'Country Code' as field_name,
        nationality_country_code as value,
        source_system_timestamp
    from changed_records
),

nationality_country_name_changes as (
    select
        worker_profile_id,
        organization_id,
        'Nationality Information' as category,
        'Country Name' as field_name,
        nationality_country_name as value,
        source_system_timestamp
    from changed_records
),

-- Combine all field changes
all_field_changes as (
    select * from slack_user_id_changes
    union all
    select * from preferred_first_name_changes
    union all
    select * from preferred_last_name_changes
    union all
    select * from display_name_changes
    union all
    select * from legal_first_name_changes
    union all
    select * from legal_middle_name_changes
    union all
    select * from legal_last_name_changes
    union all
    select * from preferred_full_name_changes
    union all
    select * from worker_status_changes
    union all
    select * from hiring_type_changes
    union all
    select * from contractor_legal_entity_name_changes
    union all
    select * from contractor_legal_entity_type_changes
    union all
    select * from timezone_changes
    union all
    select * from work_email_changes
    union all
    select * from personal_email_changes
    union all
    select * from nationality_country_code_changes
    union all
    select * from nationality_country_name_changes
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
    from all_field_changes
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
