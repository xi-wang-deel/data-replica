-- dt_ddd_int_worker_profile_employment_changes.sql

{%- set config_params = dynamic_table_config(
    schema_name='int_ddd_people',
    tags_list=['ddd_dynamic', 'worker_change_logs'],
    target_lag_value='downstream'
) -%}

{{ config(**config_params) }}

--- Get records with changed employments
with changed_employment_records as (
    select
        worker_profile_id,
        organization_id,
        source_system_timestamp,
        employments
    from {{ ref('dt_ddd_int_worker_profile_changes') }}
    qualify row_number() over (
        partition by
            worker_profile_id,
            sha2(employments::string, 256)
        order by source_system_timestamp
    ) = 1
),

-- Flatten to contract level (one row per contract per timestamp)
flattened_contracts as (
    select
        worker_profile_id,
        organization_id,
        source_system_timestamp,
        t.key as contract_id,
        t.value as contract_details,
        t.value:isPrimary::boolean as is_primary
    from
        changed_employment_records,
        lateral flatten(input => employments) as t
),

-- Extract all main fields to columns
contract_fields as (
    select
        worker_profile_id,
        organization_id,
        contract_id,
        source_system_timestamp,
        is_primary,
        contract_details['contractOid']::text as contract_oid,
        contract_details['group']['id']::text as group_id,
        contract_details['legalEntity']['id']::text as client_legal_entity_id,
        contract_details['name']::text as contract_name,
        contract_details['group']['name']::text as group_name,
        contract_details['hiringStatus']::text as hiring_status,
        contract_details['hiringType']::text as hiring_type,
        contract_details['jobTitle']::text as job_title,
        contract_details['seniority']::text as seniority,
        contract_details['startDate']::text as start_date,
        contract_details['completionDate']::text as completion_date,
        contract_details['country']::text as contract_country_code,
        contract_details['state']::text as contract_state,
        contract_details['contractStatus']::text as contract_status,
        contract_details['contractType']::text as contract_type,
        contract_details['isEnded']::text as is_ended,
        contract_details['paymentCycleStatus']::text as payment_cycle_status
    from flattened_contracts
),

-- Extract compensation data separately
main_compensation as (
    select
        worker_profile_id,
        organization_id,
        contract_id,
        source_system_timestamp,
        f.value['id']::text as compensation_id,
        f.value['type']::text as compensation_type,
        f.value['rate']::text as compensation_rate,
        f.value['scale']::text as compensation_scale,
        f.value['currency']::text as compensation_currency,
        f.value['cycleScale']::text as compensation_cycle_scale
    from
        flattened_contracts,
        lateral flatten(input => contract_details:compensations) as f
    where
        f.value['type']::string = 'MAIN'
),

-- Extract variable compensation data
variable_compensation as (
    select
        worker_profile_id,
        organization_id,
        contract_id,
        source_system_timestamp,
        f.value['id']::text as variable_compensation_id,
        f.value['variableCompensationType']::text as variable_compensation_type,
        f.value['rate']::text as variable_compensation_rate,
        f.value['scale']::text as variable_compensation_scale,
        f.value['currency']::text as variable_compensation_currency
    from
        flattened_contracts,
        lateral flatten(input => contract_details:compensations) as f
    where
        f.value['type']::string = 'VARIABLE'
),

-- Manually create row-based structure with UNION ALL
-- Contract Fields
field_changes_1 as (
    select
        worker_profile_id,
        organization_id,
        contract_id,
        'Contract Information' as category,
        'Contract Name' as field_name,
        contract_name as value,
        source_system_timestamp
    from contract_fields
),

field_changes_2 as (
    select
        worker_profile_id,
        organization_id,
        contract_id,
        'Contract Information' as category,
        'Group Name' as field_name,
        group_name as value,
        source_system_timestamp
    from contract_fields
),

field_changes_3 as (
    select
        worker_profile_id,
        organization_id,
        contract_id,
        'Contract Information' as category,
        'Hiring Status' as field_name,
        hiring_status as value,
        source_system_timestamp
    from contract_fields
),

field_changes_4 as (
    select
        worker_profile_id,
        organization_id,
        contract_id,
        'Contract Information' as category,
        'Hiring Type' as field_name,
        hiring_type as value,
        source_system_timestamp
    from contract_fields
),

field_changes_5 as (
    select
        worker_profile_id,
        organization_id,
        contract_id,
        'Contract Information' as category,
        'Job Title' as field_name,
        job_title as value,
        source_system_timestamp
    from contract_fields
),

field_changes_6 as (
    select
        worker_profile_id,
        organization_id,
        contract_id,
        'Contract Information' as category,
        'Seniority' as field_name,
        seniority as value,
        source_system_timestamp
    from contract_fields
),

field_changes_7 as (
    select
        worker_profile_id,
        organization_id,
        contract_id,
        'Contract Information' as category,
        'Start Date' as field_name,
        start_date as value,
        source_system_timestamp
    from contract_fields
),

field_changes_8 as (
    select
        worker_profile_id,
        organization_id,
        contract_id,
        'Contract Information' as category,
        'Completion Date' as field_name,
        completion_date as value,
        source_system_timestamp
    from contract_fields
),

field_changes_9 as (
    select
        worker_profile_id,
        organization_id,
        contract_id,
        'Contract Information' as category,
        'Contract Country Code' as field_name,
        contract_country_code as value,
        source_system_timestamp
    from contract_fields
),

field_changes_10 as (
    select
        worker_profile_id,
        organization_id,
        contract_id,
        'Contract Information' as category,
        'Contract State' as field_name,
        contract_state as value,
        source_system_timestamp
    from contract_fields
),

field_changes_11 as (
    select
        worker_profile_id,
        organization_id,
        contract_id,
        'Contract Information' as category,
        'Contract Status' as field_name,
        contract_status as value,
        source_system_timestamp
    from contract_fields
),

field_changes_12 as (
    select
        worker_profile_id,
        organization_id,
        contract_id,
        'Contract Information' as category,
        'Contract Type' as field_name,
        contract_type as value,
        source_system_timestamp
    from contract_fields
),

-- Main Compensation Fields
comp_changes_1 as (
    select
        worker_profile_id,
        organization_id,
        contract_id,
        'Main Compensation' as category,
        'Compensation Rate' as field_name,
        compensation_rate as value,
        source_system_timestamp
    from main_compensation
),

comp_changes_2 as (
    select
        worker_profile_id,
        organization_id,
        contract_id,
        'Main Compensation' as category,
        'Compensation Scale' as field_name,
        compensation_scale as value,
        source_system_timestamp
    from main_compensation
),

comp_changes_3 as (
    select
        worker_profile_id,
        organization_id,
        contract_id,
        'Main Compensation' as category,
        'Compensation Currency' as field_name,
        compensation_currency as value,
        source_system_timestamp
    from main_compensation
),

comp_changes_4 as (
    select
        worker_profile_id,
        organization_id,
        contract_id,
        'Main Compensation' as category,
        'Compensation Cycle Scale' as field_name,
        compensation_cycle_scale as value,
        source_system_timestamp
    from main_compensation
),

-- Variable Compensation Fields
var_comp_changes_1 as (
    select
        worker_profile_id,
        organization_id,
        contract_id,
        'Variable Compensation' as category,
        'Variable Compensation Type' as field_name,
        variable_compensation_type as value,
        source_system_timestamp
    from variable_compensation
),

var_comp_changes_2 as (
    select
        worker_profile_id,
        organization_id,
        contract_id,
        'Variable Compensation' as category,
        'Variable Compensation Rate' as field_name,
        variable_compensation_rate as value,
        source_system_timestamp
    from variable_compensation
),

var_comp_changes_3 as (
    select
        worker_profile_id,
        organization_id,
        contract_id,
        'Variable Compensation' as category,
        'Variable Compensation Scale' as field_name,
        variable_compensation_scale as value,
        source_system_timestamp
    from variable_compensation
),

var_comp_changes_4 as (
    select
        worker_profile_id,
        organization_id,
        contract_id,
        'Variable Compensation' as category,
        'Variable Compensation Currency' as field_name,
        variable_compensation_currency as value,
        source_system_timestamp
    from variable_compensation
),

-- Combine all field changes
all_fields as (
    select * from field_changes_1
    union all
    select * from field_changes_2
    union all
    select * from field_changes_3
    union all
    select * from field_changes_4
    union all
    select * from field_changes_5
    union all
    select * from field_changes_6
    union all
    select * from field_changes_7
    union all
    select * from field_changes_8
    union all
    select * from field_changes_9
    union all
    select * from field_changes_10
    union all
    select * from field_changes_11
    union all
    select * from field_changes_12
    union all
    select * from comp_changes_1
    union all
    select * from comp_changes_2
    union all
    select * from comp_changes_3
    union all
    select * from comp_changes_4
    union all
    select * from var_comp_changes_1
    union all
    select * from var_comp_changes_2
    union all
    select * from var_comp_changes_3
    union all
    select * from var_comp_changes_4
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
            partition by worker_profile_id, contract_id, field_name
            order by source_system_timestamp
        ) as old_value,
        source_system_timestamp
    from all_fields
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
