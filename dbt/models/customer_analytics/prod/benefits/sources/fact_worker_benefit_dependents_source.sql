-- fact_worker_benefit_dependents_source.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'ddd_benefits',
    tags = ['ddd', 'ddd_source'],
    enabled = False
    )
}}

with final as (
    select

        -- Basic info
        {{ dbt_utils.generate_surrogate_key(['b.unique_key', 'coalesce(us_employee_cbd.dependent_id::string, peo_dep.peo_employee_dependent_id::string)']) }}
            as unique_key,
        b.benefit_id,
        b.contract_oid as contract_id,
        b.deel_people_id,
        b.organization_uuid as organization_id,
        b.currency,
        b.contract_category,
        b.benefit_name,
        b.employee_provider_name,
        b.employee_plan_name,
        b.benefit_plan_year,
        b.preferred_full_name,
        b.employee_status,
        b.enrolment_status,

        -- Dependent/Beneficiary Enrollment info
        (
            case
                when b.contract_type = 'peo' then peo_dep.is_beneficiary
                else (coalesce(ued.dependent_type = 'BENEFICIARY', false))
            end
        ) as is_beneficiary,
        (
            case
                when b.contract_type = 'peo' then peo_dep.beneficiary_type
                else ued.beneficiary_type
            end
        ) as beneficiary_type,
        (
            case
                when b.contract_type = 'peo' then peo_dep.benefit_percent
                else ued.benefit_percent
            end
        ) as dependent_benefit_percent,
        -- US Benefits - Dependent
        (
            case
                when b.contract_type = 'peo' then peo_dep.benefit_relation_type
                else ued.relation_type
            end
        ) as dependent_relation_type,
        (
            case
                when b.contract_type = 'peo' then peo_dep.first_name
                else ued.first_name
            end
        ) as dependent_first_name,
        (
            case
                when b.contract_type = 'peo' then peo_dep.last_name
                else ued.last_name
            end
        ) as dependent_last_name,
        (
            case
                when b.contract_type = 'peo' then peo_dep.gender
                when b.contract_type = 'eor' then null
                else ued.gender
            end
        ) as dependent_gender,
        (
            case
                when b.contract_type = 'peo' then peo_dep.ssn
                when b.contract_type = 'eor' then null
                else ued.social_security_number
            end
        ) as dependent_ssn,
        (
            case
                when b.contract_type = 'peo' then peo_dep.email
                when b.contract_type = 'eor' then null
                else ued.email
            end
        ) as dependent_email,
        (
            case
                when b.contract_type = 'peo' then peo_dep.birth_date
                when b.contract_type = 'eor' then null
                else ued.date_of_birth
            end
        ) as dependent_date_of_birth,
        (
            case
                when b.contract_type = 'peo' then peo_dep.home_city
                when b.contract_type = 'eor' then null
                else ued.city
            end
        ) as dependent_address_city,
        (
            case
                when b.contract_type = 'peo' then peo_dep.home_address
                when b.contract_type = 'eor' then null
                else concat(ued.address, ' ', ued.address_line_2)
            end
        ) as dependent_address_street,
        (
            case
                when b.contract_type = 'peo' then peo_dep.home_zip_code
                when b.contract_type = 'eor' then null
                else ued.zip
            end
        ) as dependent_address_zip,
        (
            case
                when b.contract_type = 'peo' then peo_dep.home_state
                when b.contract_type = 'eor' then null
                else ued.state
            end
        ) as dependent_address_state,
        (
            case
                when b.contract_type = 'peo' then peo_dep.is_student
                when b.contract_type = 'eor' then null
                else ued.is_full_time_student
            end
        ) as dependent_is_full_time_student,
        (
            case
                when b.contract_type = 'peo' then peo_dep.is_tobacco_user
                when b.contract_type = 'eor' then null
                else ued.is_tobacco_user
            end
        ) as dependent_is_tobacco_user,
        (
            case
                when b.contract_type = 'peo' then peo_dep.has_disability
                when b.contract_type = 'eor' then null
                else ued.has_disability
            end
        ) as dependent_has_disability
    from
        {{ ref('ddd_int_worker_benefits') }} as b
        left join {{ ref('stg_deel_benefits__contract_benefit_dependents') }} as us_employee_cbd
            on b.benefit_id = us_employee_cbd.ba_contract_benefit_id
        left join {{ ref('stg_deel_benefits__benefit_dependents') }} as ued
            on us_employee_cbd.dependent_id = ued.ba_benefit_dependent_id
        left join {{ ref('stg_deel_peo__peo_employee_dependents') }} as peo_dep
            on b.peo_employee_benefit_id = peo_dep.benefit_id
)

select *
from final
