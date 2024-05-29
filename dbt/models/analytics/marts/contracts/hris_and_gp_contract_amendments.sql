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
        -- GP
        a.is_effective_date_changed,
        a.is_division_changed,
        a.is_variable_compensations_changed,
        a.is_rate_changed,
        a.is_per_changed,
        -- HRIS
        a.is_agreement_start_date_changed,
        a.is_agreement_creation_date_changed,
        a.is_start_date_changed,
        a.is_employment_agreement_end_date_changed,
        a.is_street_changed,
        a.is_city_changed,
        a.is_state_changed,
        a.is_zip_code_changed,
        a.is_country_changed,
        a.is_work_email_changed,
        a.is_employment_terms_changed,
        a.is_seniority_level_changed,
        -- Common
        a.is_birthday_changed,
        a.is_legal_first_name_changed,
        a.is_legal_last_name_changed,
        a.is_personal_email_changed,
        a.is_phone_number_changed,
        a.is_preferred_name_changed,
        a.is_employees_nationality_changed,
        a.is_work_location_changed,
        a.is_department_changed,
        a.is_direct_report_changed,
        a.is_direct_manager_changed,
        a.is_employment_type_changed,
        a.is_part_time_percentage_changed,
        a.is_job_title_changed,
        a.is_blood_type_changed,
        a.is_modification_reason_changed,
        a.is_custom_modification_reason_changed,


        -- Timestamps
        a.worker_signed_at,
        a.client_signed_at,
        a.effective_date,
        a.created_at,
        a.updated_at,
        a.deleted_at

    from {{ ref('stg_deel_amendments__amendments') }} as a
        left join {{ ref('int_contracts') }} as c
            on a.contract_oid = c.contract_oid
    where c.organization_id != '34305'

)

select *
from final
