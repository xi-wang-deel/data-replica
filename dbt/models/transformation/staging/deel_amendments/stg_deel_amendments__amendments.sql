-- stg_deel_amendments__amendments.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_amendments',
    tags = ['hourly']
  )
}}

with cte_source as (
    select * from {{ source('deel_amendments_stream', 'amendments') }}
)

select

    -- IDs
    a.id as amendment_id,
    a.contract_oid,
    a.signed_by_client_profile_id,
    a.signed_by_worker_profile_id,

    -- Strings
    a.status as amendment_status,
    a.change_reason,
    a.file_key,
    a.client_signature,
    a.worker_signature,

    -- Booleans
    -- Amended fields
    -- GP
    max(iff(lower(f.value:label::text) = 'Effective date', true, false)) as is_effective_date_changed,
    max(iff(lower(f.value:label::text) = 'Division', true, false)) as is_division_changed,
    max(iff(lower(f.value:label::text) = 'Variable compensations', true, false)) as is_variable_compensations_changed,
    max(iff(lower(f.value:label::text) = 'Rate', true, false)) as is_rate_changed,
    max(iff(lower(f.value:label::text) = 'Per', true, false)) as is_per_changed,
    -- HRIS
    max(iff(lower(f.value:label::text) = 'Agreement start date', true, false)) as is_agreement_start_date_changed,
    max(iff(lower(f.value:label::text) = 'Agreement creation date', true, false)) as is_agreement_creation_date_changed,
    max(iff(lower(f.value:label::text) = 'Start date', true, false)) as is_start_date_changed,
    max(iff(lower(f.value:label::text) = 'Employment agreement end date', true, false)) as is_employment_agreement_end_date_changed,
    max(iff(lower(f.value:label::text) = 'Street', true, false)) as is_street_changed,
    max(iff(lower(f.value:label::text) = 'City', true, false)) as is_city_changed,
    max(iff(lower(f.value:label::text) = 'State', true, false)) as is_state_changed,
    max(iff(lower(f.value:label::text) = 'Zip code', true, false)) as is_zip_code_changed,
    max(iff(lower(f.value:label::text) = 'Country', true, false)) as is_country_changed,
    max(iff(lower(f.value:label::text) = 'Work email', true, false)) as is_work_email_changed,

    max(iff(lower(f.value:label::text) = 'Employment terms', true, false)) as is_employment_terms_changed,
    max(iff(lower(f.value:label::text) = 'Seniority level', true, false)) as is_seniority_level_changed,
    -- Common
    max(iff(lower(f.value:label::text) = 'Birthday', true, false)) as is_birthday_changed,
    max(iff(lower(f.value:label::text) = 'Legal first name', true, false)) as is_legal_first_name_changed,
    max(iff(lower(f.value:label::text) = 'Legal last name', true, false)) as is_legal_last_name_changed,
    max(iff(lower(f.value:label::text) = 'Personal email', true, false)) as is_personal_email_changed,
    max(iff(lower(f.value:label::text) = 'Phone number', true, false)) as is_phone_number_changed,
    max(iff(lower(f.value:label::text) = 'Preferred name', true, false)) as is_preferred_name_changed,
    max(iff(lower(f.value:label::text) = 'Employee’s nationality', true, false)) as is_employees_nationality_changed,
    max(iff(lower(f.value:label::text) = 'Work location', true, false)) as is_work_location_changed,
    max(iff(lower(f.value:label::text) = 'Department', true, false)) as is_department_changed,
    max(iff(lower(f.value:label::text) = 'Direct report', true, false)) as is_direct_report_changed,
    max(iff(lower(f.value:label::text) = 'Direct manager', true, false)) as is_direct_manager_changed,
    max(iff(lower(f.value:label::text) = 'Employment type', true, false)) as is_employment_type_changed,
    max(iff(lower(f.value:label::text) = 'Part time percentage', true, false)) as is_part_time_percentage_changed,
    max(iff(lower(f.value:label::text) = 'Job title', true, false)) as is_job_title_changed,
    max(iff(lower(f.value:label::text) = 'Blood type', true, false)) as is_blood_type_changed,
    max(iff(lower(f.value:label::text) = 'Modification reason', true, false)) as is_modification_reason_changed,
    max(iff(lower(f.value:label::text) = 'Custom modification reason', true, false)) as is_custom_modification_reason_changed,


    -- Timestamps
    a.worker_signed_at::timestamp_tz as worker_signed_at,
    a.client_signed_at::timestamp_tz as client_signed_at,
    a.effective_date::timestamp_tz as effective_date,
    a.created_at::timestamp_tz as created_at,
    a.updated_at::timestamp_tz as updated_at,
    a.deleted_at::timestamp_tz as deleted_at,

    -- Variants
    parse_json(a.exhibit_data)::string as exhibit_data

from cte_source as a
    cross join lateral flatten(input => parse_json(a.exhibit_data)) as f
where a."_meta/op" != 'd' and a.deleted_at is null
group by all
