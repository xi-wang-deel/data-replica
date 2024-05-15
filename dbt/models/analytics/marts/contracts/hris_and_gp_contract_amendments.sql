--  hris_and_gp_contract_amendments.sql

{{
  config(
    materialized = 'table',
    unique_key = 'amendment_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'contracts',
    tags = ['hourly'],
  )
}}

with final as (
    select

        -- IDs
        a.amendment_id,
        a.contract_oid,
        a.signed_by_client_profile_id,
        a.signed_by_worker_profile_id,
        c.organization_id,

        -- Strings
        a.amendment_status,
        a.change_reason,
        a.file_key,
        a.client_signature,
        a.worker_signature,
        c.contract_type_main,
        c.legal_company_name_clean,

        -- Booleans
        c.is_active_now as is_contract_active,
        -- Amended fields
        max(iff(lower(f.value:label::text) = 'Effective date', true, false)) as is_effective_date_changed,
        max(iff(lower(f.value:label::text) = 'Birthday', true, false)) as is_birthday_changed,
        max(iff(lower(f.value:label::text) = 'Legal first name', true, false)) as is_legal_first_name_changed,
        max(iff(lower(f.value:label::text) = 'Legal last name', true, false)) as is_legal_last_name_changed,
        max(iff(lower(f.value:label::text) = 'Personal email', true, false)) as is_personal_email_changed,
        max(iff(lower(f.value:label::text) = 'Phone number', true, false)) as is_phone_number_changed,
        max(iff(lower(f.value:label::text) = 'Preferred name', true, false)) as is_preferred_name_changed,
        max(iff(lower(f.value:label::text) = 'Employee’s nationality', true, false)) as is_employees_nationality_changed,
        max(iff(lower(f.value:label::text) = 'Division', true, false)) as is_division_changed,
        max(iff(lower(f.value:label::text) = 'Direct report', true, false)) as is_direct_report_changed,
        max(iff(lower(f.value:label::text) = 'Direct manager', true, false)) as is_direct_manager_changed,
        max(iff(lower(f.value:label::text) = 'Modification reason', true, false)) as is_modification_reason_changed,
        max(iff(lower(f.value:label::text) = 'Custom modification reason', true, false)) as is_custom_modification_reason_changed,
        max(iff(lower(f.value:label::text) = 'Employment type', true, false)) as is_employment_type_changed,
        max(iff(lower(f.value:label::text) = 'Variable compensations', true, false)) as is_variable_compensations_changed,
        max(iff(lower(f.value:label::text) = 'Rate', true, false)) as is_rate_changed,
        max(iff(lower(f.value:label::text) = 'Per', true, false)) as is_per_changed,
        max(iff(lower(f.value:label::text) = 'Work location', true, false)) as is_work_location_changed,
        max(iff(lower(f.value:label::text) = 'Department', true, false)) as is_department_changed,
        max(iff(lower(f.value:label::text) = 'Part time percentage', true, false)) as is_part_time_percentage_changed,
        max(iff(lower(f.value:label::text) = 'Job title', true, false)) as is_job_title_changed,
        max(iff(lower(f.value:label::text) = 'Blood type', true, false)) as is_blood_type_changed,

        -- Timestamps
        a.worker_signed_at,
        a.client_signed_at,
        a.effective_date,
        a.created_at,
        a.updated_at,
        a.deleted_at

    from {{ ref('stg_deel_amendments__amendments') }} as a
        cross join lateral flatten(input => a.exhibit_data) as f
        left join {{ ref('int_contracts') }} as c
            on a.contract_oid = c.contract_oid
    where c.organization_id != '34305'
    group by all

)

select *
from final
