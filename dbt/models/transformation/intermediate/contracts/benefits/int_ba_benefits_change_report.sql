--int_ba_benefits_change_report.sql

{{ config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly', 'eor']
) }}

with benefit_base as (

    select

        ba_contract_benefit_id,
        contract_id,
        contract_type,
        created_at,
        updated_at,
        null as is_full_time_student,
        is_employee_tobacco_user,
        has_employee_disability,
        start_at,
        end_at,
        status as enrollment_status,
        benefit_type as benefit_type,
        employee_selected_provider_id,
        employee_selected_provider_name,
        employee_selected_provider_currency,
        is_employee_selected_provider_administered_by_deel,
        employee_selected_plan_name,
        contribution_period,
        employee_period_contribution,
        client_period_contribution,
        total_period_contribution,
        client_total_contribution,
        employee_total_contribution,
        employee_contribution_value,
        employee_contribution_type,
        total_annual_contribution,
        first_billing_at,
        ended_at,
        offered_through_qle_id,
        offered_through_oe_id,
        client_employee_contribution_type,
        client_dependent_contribution_type,
        client_employee_contribution_value,
        client_dependent_contribution_value,
        enrolled_at,
        coverage_start_at,
        billing_ended_at

    from {{ ref('int_ba_benefits') }}
),

contract as (

    select

        contract.contract_id,
        contract.contract_oid,
        iff(contract.contract_type = 'eor', contract.client_profile_id, contract.contractor_profile_id) as employee_id,
        contract.gender,
        profile.first_name,
        profile.last_name,
        profile.birth_date,
        coalesce(
            contract.data['additionalInfo']['socialSecurityNumber']::varchar,
            contract.data['additionalInfo']['socialSecurity']::varchar,
            contract.data['additionalInfo']['socialInsuranceNumber']::varchar,
            contract.data['additionalInfo']['socicalSecurityIdNumber']::varchar,
            contract.data['additionalInfo']['socialInsurance']::varchar,
            contract.data['additionalInfo']['insuranceNumber']::varchar,
            contract.data['additionalInfo']['cpr_social_security_number']::varchar,
            contract.data['additionalInfo']['nationalInsuranceNumber']::varchar
        ) as social_security_number,
        profile.email,
        profile.phone_number as home_phone,
        contract.currency

    from {{ ref('stg_deel_public__contract') }} as contract
        left join {{ ref('stg_deel_public__eor_contracts') }} as eorcontract
            on eorcontract.contract_id = contract.contract_id
        left join {{ ref('stg_deel_public__profile') }} as profile
            on coalesce(eorcontract.employee_profile_id, contract.contractor_profile_id) = profile.profile_id
            --if eor contract then join on employee profile id
),

address as (

    select

        contract_address_id,
        address_id,
        contract_id,
        street as address_line_1,
        city,
        state,
        zip

    from {{ ref('int_contract_addresses') }}
),

job_info as (

    select

        employment.contract_oid,
        employment_terms.job_title,
        employment_terms.rate as salary

    from
        {{ ref('stg_deel_employment__employments') }} as employment
        left join {{ ref('stg_deel_employment__employment_terms') }} as employment_terms
            on employment_terms.employment_id = employment.employment_id
    qualify row_number() over (partition by employment.contract_oid order by employment_terms.created_at desc) = 1
),

contract_base as (

    select

        contract.contract_id,
        contract.contract_oid,
        contract.employee_id,
        contract.first_name,
        contract.last_name,
        contract.birth_date,
        contract.gender,
        contract.social_security_number,
        contract.email,
        address.address_line_1,
        address.city,
        address.state,
        address.zip,
        contract.home_phone,
        job_info.job_title,
        job_info.salary,
        contract.currency as salary_currency

    from contract
        left join address
            on contract.contract_id = address.contract_id
        left join job_info
            on contract.contract_oid = job_info.contract_oid
),

ba_contract_benefit_base as (

    select

        'CONTRACT_BENEFIT' as union_table,--for debugging data
        benefit_base.ba_contract_benefit_id,
        benefit_base.offered_through_qle_id,
        benefit_base.offered_through_oe_id,
        benefit_base.contract_id,
        benefit_base.contract_type,
        benefit_base.created_at,
        benefit_base.updated_at,
        case
            when benefit_base.enrollment_status in ('ENROLLED', 'ENROLLED_PENDING_PROCESS') then 'JOINER'
            when benefit_base.enrollment_status in ('OPTED_OUT_PENDING_PROCESS', 'OPTED_OUT', 'EXPIRED', 'NOT_ENROLLED') then 'LEAVER'
            when benefit_base.enrollment_status in ('AWAITING_CONTRACT_ACTIVATION', 'AWAITING_ENROLLMENT') then 'PENDING'
        end as change_type,
        case
            when benefit_base.offered_through_oe_id is not null and boe.ends_at < benefit_base.created_at then 'NEW_HIRE'
            when benefit_base.offered_through_qle_id is not null then 'QLE'
            when benefit_base.offered_through_oe_id is not null then 'OPEN_ENROLLMENT'
            else 'NEW_HIRE'
        end as change_event,
        contract_base.employee_id,
        contract_base.contract_oid,
        'EMPLOYEE' as relation_type,
        contract_base.first_name,
        contract_base.last_name,
        contract_base.gender,
        contract_base.birth_date,
        contract_base.social_security_number,
        contract_base.email,
        contract_base.address_line_1,
        null as address_line_2,
        contract_base.city,
        contract_base.state,
        contract_base.zip,
        contract_base.home_phone,
        null as work_phone,
        benefit_base.is_full_time_student,
        benefit_base.is_employee_tobacco_user as is_tobacco_user,
        benefit_base.has_employee_disability as has_disability,
        benefit_base.start_at,
        benefit_base.end_at,
        contract_base.job_title,
        contract_base.salary,
        contract_base.salary_currency,
        benefit_base.enrollment_status,
        benefit_base.first_billing_at as benefit_effective_date,
        benefit_base.ended_at as benefit_end_date,
        benefit_base.benefit_type,
        benefit_base.employee_selected_provider_name,
        benefit_base.employee_selected_provider_currency,
        benefit_base.is_employee_selected_provider_administered_by_deel,
        benefit_base.employee_selected_plan_name,
        benefit_base.employee_period_contribution,
        benefit_base.client_total_contribution,
        benefit_base.employee_total_contribution,
        benefit_base.employee_contribution_value,
        benefit_base.employee_contribution_type,
        benefit_base.contribution_period,
        benefit_base.client_period_contribution,
        benefit_base.total_period_contribution,
        benefit_base.total_annual_contribution,
        benefit_base.client_employee_contribution_type,
        benefit_base.client_dependent_contribution_type,
        benefit_base.client_employee_contribution_value,
        benefit_base.client_dependent_contribution_value,
        null as beneficiary_type,
        null as beneficiary_amount,
        null as qle_event,
        null as qle_date,
        null as qle_status,
        benefit_base.enrolled_at,
        benefit_base.coverage_start_at,
        benefit_base.billing_ended_at

    from benefit_base
        left join contract_base
            on benefit_base.contract_id = contract_base.contract_id
        left join {{ ref('stg_deel_public__ba_open_enrollments') }} as boe
            on benefit_base.employee_selected_provider_id = boe.benefit_provider_id
),

ba_benefit_dependent_base as (

    select

        'DEPENDENT' as union_table,--for debugging data
        contract_dependent.ba_contract_benefit_id,
        ba_contract_benefit_base.offered_through_qle_id,
        ba_contract_benefit_base.offered_through_oe_id,
        ba_contract_benefit_base.contract_id,
        ba_contract_benefit_base.contract_type,
        contract_dependent.created_at,
        greatest(contract_dependent.updated_at, dependent.updated_at) as updated_at,
        ba_contract_benefit_base.change_type,
        ba_contract_benefit_base.change_event,
        ba_contract_benefit_base.employee_id,
        ba_contract_benefit_base.contract_oid,
        coalesce(dependent.relation_type, dependent.dependent_type) as relation_type, -- Possible values: SPOUSE, CHILD, BENEFICIARY
        dependent.first_name,
        dependent.last_name,
        dependent.gender,
        dependent.date_of_birth as birth_date,
        dependent.social_security_number,
        dependent.email,
        dependent.address as address_line_1,
        dependent.address_line_2,
        dependent.city,
        dependent.state,
        dependent.zip,
        dependent.home_phone,
        dependent.work_phone,
        dependent.is_full_time_student,
        dependent.is_tobacco_user,
        dependent.has_disability,
        ba_contract_benefit_base.start_at,
        ba_contract_benefit_base.end_at,
        ba_contract_benefit_base.job_title,
        ba_contract_benefit_base.salary,
        ba_contract_benefit_base.salary_currency,
        ba_contract_benefit_base.enrollment_status,
        ba_contract_benefit_base.benefit_effective_date,
        ba_contract_benefit_base.benefit_end_date,
        ba_contract_benefit_base.benefit_type,
        ba_contract_benefit_base.employee_selected_provider_name,
        ba_contract_benefit_base.employee_selected_provider_currency,
        ba_contract_benefit_base.is_employee_selected_provider_administered_by_deel,
        ba_contract_benefit_base.employee_selected_plan_name,
        ba_contract_benefit_base.employee_period_contribution,
        ba_contract_benefit_base.client_total_contribution,
        ba_contract_benefit_base.employee_total_contribution,
        ba_contract_benefit_base.employee_contribution_value,
        ba_contract_benefit_base.employee_contribution_type,
        ba_contract_benefit_base.contribution_period,
        ba_contract_benefit_base.client_period_contribution,
        ba_contract_benefit_base.total_period_contribution,
        ba_contract_benefit_base.total_annual_contribution,
        ba_contract_benefit_base.client_employee_contribution_type,
        ba_contract_benefit_base.client_dependent_contribution_type,
        ba_contract_benefit_base.client_employee_contribution_value,
        ba_contract_benefit_base.client_dependent_contribution_value,
        dependent.beneficiary_type,
        dependent.benefit_percent as beneficiary_amount,
        null as qle_event,
        null as qle_date,
        null as qle_status,
        contract_dependent.enrolled_date as enrolled_at,
        contract_dependent.coverage_start_date as coverage_start_at,
        contract_dependent.dependent_benefit_amount,
        contract_dependent.ba_contract_benefit_dependent_id,
        null as billing_ended_at

    from {{ ref('stg_deel_public__ba_contract_benefit_dependents') }} as contract_dependent
        left join {{ ref('stg_deel_public__ba_benefit_dependents') }} as dependent
            on dependent.ba_benefit_dependent_id = contract_dependent.dependent_id
        left join ba_contract_benefit_base
            on ba_contract_benefit_base.ba_contract_benefit_id = contract_dependent.ba_contract_benefit_id

),

final as (

    select

        -- IDs
        {{ dbt_utils.generate_surrogate_key(['ba_contract_benefit_id', 'employee_id']) }}
            as unique_key,
        ba_contract_benefit_id,
        contract_id,
        contract_oid,
        employee_id,

        -- Strings
        union_table,
        contract_type,
        change_type,
        change_event,
        relation_type,
        first_name,
        last_name,
        gender,
        social_security_number,
        email,
        address_line_1,
        address_line_2,
        city,
        state,
        zip,
        home_phone,
        work_phone,
        job_title,
        enrollment_status,
        benefit_type,
        employee_selected_provider_name,
        employee_selected_provider_currency,
        is_employee_selected_provider_administered_by_deel,
        employee_selected_plan_name,
        employee_contribution_type,
        client_employee_contribution_type,
        client_dependent_contribution_type,
        beneficiary_type,
        qle_event,
        qle_status,
        salary_currency,

        -- Numerics
        salary,
        employee_period_contribution,
        client_total_contribution,
        employee_total_contribution,
        employee_contribution_value,
        contribution_period,
        client_period_contribution,
        total_period_contribution,
        total_annual_contribution,
        client_employee_contribution_value,
        client_dependent_contribution_value,
        beneficiary_amount,
        null as dependent_benefit_amount,

        -- Booleans
        is_full_time_student,
        is_tobacco_user,
        has_disability,

        -- Dates
        birth_date,
        benefit_effective_date,
        benefit_end_date,
        qle_date,

        -- Timestamps
        start_at,
        end_at,
        created_at,
        updated_at,
        enrolled_at,
        coverage_start_at,
        billing_ended_at


    from ba_contract_benefit_base

    union all

    select

        -- IDs
        {{ dbt_utils.generate_surrogate_key(['ba_contract_benefit_id', 'ba_contract_benefit_dependent_id']) }}
            as unique_key,
        ba_contract_benefit_id,
        contract_id,
        contract_oid,
        employee_id,

        -- Strings
        union_table,
        contract_type,
        change_type,
        change_event,
        relation_type,
        first_name,
        last_name,
        gender,
        social_security_number,
        email,
        address_line_1,
        address_line_2,
        city,
        state,
        zip,
        home_phone,
        work_phone,
        job_title,
        enrollment_status,
        benefit_type,
        employee_selected_provider_name,
        employee_selected_provider_currency,
        is_employee_selected_provider_administered_by_deel,
        employee_selected_plan_name,
        employee_contribution_type,
        client_employee_contribution_type,
        client_dependent_contribution_type,
        beneficiary_type,
        qle_event,
        qle_status,
        salary_currency,

        -- Numerics
        salary,
        employee_period_contribution,
        client_total_contribution,
        employee_total_contribution,
        employee_contribution_value,
        contribution_period,
        client_period_contribution,
        total_period_contribution,
        total_annual_contribution,
        client_employee_contribution_value,
        client_dependent_contribution_value,
        beneficiary_amount,
        dependent_benefit_amount,

        -- Booleans
        is_full_time_student,
        is_tobacco_user,
        has_disability,

        -- Dates
        birth_date,
        benefit_effective_date,
        benefit_end_date,
        qle_date,

        -- Timestamps
        start_at,
        end_at,
        created_at,
        updated_at,
        enrolled_at,
        coverage_start_at,
        billing_ended_at

    from ba_benefit_dependent_base

)

select
    *
from final
