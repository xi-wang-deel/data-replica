--int_ba_benefits_change_report.sql

{{ config(
    materialized = "table",
    schema = "contracts",
    tags = ['hourly', 'eor']
) }}

with benefit_base as (

    select

        ba_contract_benefit_id,
        contract_id,
        contract_type,
        created_at,
        null as is_full_time_student,
        is_employee_tobacco_user,
        has_employee_disability,
        start_at,
        end_at,
        status as enrollment_status,
        employee_selected_benefit_type as benefit_type,
        employee_selected_provider_name,
        employee_selected_plan_name,
        contribution_period,
        employee_period_contribution,
        client_period_contribution,
        total_period_contribution,
        employee_total_contribution,
        employee_contribution_value,
        employee_contribution_type,
        first_billing_at,
        ended_at,
        offered_through_qle_id,
        offered_through_oe_id

    from {{ ref('int_ba_benefits') }}
),

contract as (

    select

        c.contract_id,
        c.contract_oid, 
        iff(c.contract_type = 'eor', c.client_profile_id, c.contractor_profile_id) as employee_id,
        c.gender,
        p.first_name,
        p.last_name,
        p.birth_date,
        coalesce(c.data['additionalInfo']['socialSecurityNumber']::varchar,
        c.data['additionalInfo']['socialSecurity']::varchar,
        c.data['additionalInfo']['socialInsuranceNumber']::varchar,
        c.data['additionalInfo']['socicalSecurityIdNumber']::varchar,
        c.data['additionalInfo']['socialInsurance']::varchar,
        c.data['additionalInfo']['insuranceNumber']::varchar,
        c.data['additionalInfo']['cpr_social_security_number']::varchar,
        c.data['additionalInfo']['nationalInsuranceNumber']::varchar) as social_security_number, 
        p.email,
        p.phone_number as home_phone,
        c.currency

    from {{ ref('stg_deel_public__contract') }} as c
    left join {{ ref('stg_deel_public__eor_contracts') }} as e
        on e.contract_id = c.contract_id
    left join {{ ref('stg_deel_public__profile') }} as p 
        on coalesce(e.employee_profile_id, c.contractor_profile_id) = p.profile_id --if eor contract then join on employee profile id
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

        de.contract_oid,
        et.job_title,
        et.rate as salary

    from
        {{ ref('stg_deel_employment__employments') }} as de
        left join {{ ref('stg_deel_employment__employment_terms') }} as et
            on et.employment_id = de.employment_id
    qualify row_number() over (partition by de.contract_oid order by et.created_at desc) = 1
),

contract_base as (

    select

        c.contract_id,
        c.contract_oid,
        c.employee_id,
        c.first_name,
        c.last_name,
        c.birth_date,
        c.gender,
        c.social_security_number,
        c.email,
        a.address_line_1,
        a.city,
        a.state,
        a.zip,
        c.home_phone,
        j.job_title,
        j.salary,
        c.currency as salary_currency

    from contract as c 
    left join address as a 
        on a.contract_id = c.contract_id
    left join job_info as j 
        on j.contract_oid = c.contract_oid
),

ba_contract_benefit_base as (

    select

        'CONTRACT_BENEFIT' as union_table, --for debugging data
        bb.ba_contract_benefit_id,
        bb.offered_through_qle_id,
        bb.offered_through_oe_id,
        bb.contract_id,
        bb.contract_type,
        bb.created_at,
        case when bb.enrollment_status in ('ENROLLED', 'ENROLLED_PENDING_PROCESS') then 'JOINER'
            when bb.enrollment_status in ('OPTED_OUT_PENDING_PROCESS', 'OPTED_OUT') then 'LEAVER'
        end as change_type,
        cb.employee_id,
        cb.contract_oid,
        'EMPLOYEE' as relation_type,
        cb.first_name,
        cb.last_name,
        cb.gender,
        cb.birth_date,
        cb.social_security_number,
        cb.email,
        cb.address_line_1,
        null as address_line_2,
        cb.city,
        cb.state,
        cb.zip,
        cb.home_phone,
        null as work_phone,
        bb.is_full_time_student,
        bb.is_employee_tobacco_user as is_tobacco_user,
        bb.has_employee_disability as has_disability,
        bb.start_at,
        bb.end_at,
        cb.job_title,
        cb.salary,
        cb.salary_currency,
        bb.enrollment_status,
        bb.first_billing_at as benefit_effective_date,
        bb.ended_at as benefit_end_date,
        bb.benefit_type,
        bb.employee_selected_provider_name,
        bb.employee_selected_plan_name,
        bb.employee_period_contribution,
        bb.employee_total_contribution,
        bb.employee_contribution_value,
        bb.employee_contribution_type,
        bb.contribution_period,
        bb.client_period_contribution,
        bb.total_period_contribution,
        null as beneficiary_type,
        null as beneficiary_amount,
        null as qle_event,
        null as qle_date,
        null as qle_status

    from benefit_base as bb
    left join contract_base as cb 
        on cb.contract_id = bb.contract_id
),

ba_benefit_dependent_base as (

    select

        'DEPENDENT' as union_table, --for debugging data
        cbd.ba_contract_benefit_id,
        bb.offered_through_qle_id,
        bb.offered_through_oe_id,
        bb.contract_id,
        bb.contract_type,
        cbd.created_at,
        bb.change_type,
        bb.employee_id,
        bb.contract_oid,
        case when bd.beneficiary_type is null then 'DEPENDENT'
            when bd.relation_type is null then 'BENEFICIARY'
        else bd.relation_type end as relation_type,
        bd.first_name,
        bd.last_name,
        bd.gender,
        bd.date_of_birth as birth_date,
        bd.social_security_number,
        bd.email,
        bd.address as address_line_1,
        bd.address_line_2,
        bd.city,
        bd.state,
        bd.zip,
        bd.home_phone,
        bd.work_phone,
        bd.is_full_time_student,
        bd.is_tobacco_user,
        bd.has_disability,
        bb.start_at,
        bb.end_at,
        bb.job_title,
        bb.salary,
        bb.salary_currency,
        bb.enrollment_status,
        bb.benefit_effective_date,
        bb.benefit_end_date,
        bb.benefit_type,
        bb.employee_selected_provider_name,
        bb.employee_selected_plan_name,
        bb.employee_period_contribution,
        bb.employee_total_contribution,
        bb.employee_contribution_value,
        bb.employee_contribution_type,
        bb.contribution_period,
        bb.client_period_contribution,
        bb.total_period_contribution,
        bd.beneficiary_type,
        bd.benefit_percent as beneficiary_amount,
        null as qle_event,
        null as qle_date,
        null as qle_status

    from {{ ref('stg_deel_public__ba_contract_benefit_dependents') }} as cbd
    left join {{ ref('stg_deel_public__ba_benefit_dependents') }} as bd 
        on bd.ba_benefit_dependent_id = cbd.dependent_id
    left join ba_contract_benefit_base as bb 
        on bb.ba_contract_benefit_id = cbd.ba_contract_benefit_id

),

ba_qualifying_life_event_base as (

    select

        'QLE' as union_table, --for debugging data
        bb.ba_contract_benefit_id,
        bb.offered_through_qle_id,
        bb.offered_through_oe_id,
        bb.contract_id,
        bb.contract_type,
        qle.created_at,
        'QLE' as change_type,
        bb.employee_id,
        bb.contract_oid,
        'EMPLOYEE' as relation_type,
        bb.first_name,
        bb.last_name,
        bb.gender,
        bb.birth_date,
        bb.social_security_number,
        bb.email,
        bb.address_line_1,
        bb.address_line_2,
        bb.city,
        bb.state,
        bb.zip,
        bb.home_phone,
        bb.work_phone,
        bb.is_full_time_student,
        bb.is_tobacco_user,
        bb.has_disability,
        bb.start_at,
        bb.end_at,
        bb.job_title,
        bb.salary,
        bb.salary_currency,
        bb.enrollment_status,
        bb.benefit_effective_date,
        bb.benefit_end_date,
        bb.benefit_type,
        bb.employee_selected_provider_name,
        bb.employee_selected_plan_name,
        bb.employee_period_contribution,
        bb.employee_total_contribution,
        bb.employee_contribution_value,
        bb.employee_contribution_type,
        bb.contribution_period,
        bb.client_period_contribution,
        bb.total_period_contribution,
        null as beneficiary_type,
        null as beneficiary_amount,
        qle.event_type as qle_event,
        qle.event_date as qle_date, 
        qle.status as qle_status

    from {{ ref('stg_deel_public__ba_qualifying_life_events') }} as qle
    left join ba_contract_benefit_base as bb on bb.offered_through_qle_id = qle.ba_qualifying_life_event_id
),

ba_open_enrollment_base as (

    select

        'OPEN_ENROLLMENT' as union_table,
        bb.ba_contract_benefit_id,
        bb.offered_through_qle_id,
        bb.offered_through_oe_id,
        bb.contract_id,
        bb.contract_type,
        oe.created_at,
        'OPEN_ENROLLMENT' as change_type,
        bb.employee_id,
        bb.contract_oid,
        'EMPLOYEE' as relation_type,
        bb.first_name,
        bb.last_name,
        bb.gender,
        bb.birth_date,
        bb.social_security_number,
        bb.email,
        bb.address_line_1,
        bb.address_line_2,
        bb.city,
        bb.state,
        bb.zip,
        bb.home_phone,
        bb.work_phone,
        bb.is_full_time_student,
        bb.is_tobacco_user,
        bb.has_disability,
        bb.start_at,
        bb.end_at,
        bb.job_title,
        bb.salary,
        bb.salary_currency,
        bb.enrollment_status,
        bb.benefit_effective_date,
        bb.benefit_end_date,
        bb.benefit_type,
        bb.employee_selected_provider_name,
        bb.employee_selected_plan_name,
        bb.employee_period_contribution,
        bb.employee_total_contribution,
        bb.employee_contribution_value,
        bb.employee_contribution_type,
        bb.contribution_period,
        bb.client_period_contribution,
        bb.total_period_contribution,
        null as beneficiary_type,
        null as beneficiary_amount,
        null as qle_event,
        null as qle_date, 
        null as qle_status

    from {{ ref('stg_deel_public__ba_open_enrollments') }} as oe
    left join ba_contract_benefit_base as bb on bb.offered_through_oe_id = oe.open_enrollment_id

),

final as (

    select *
    from ba_contract_benefit_base

    union all 

    select *
    from ba_benefit_dependent_base

    union all 

    select * 
    from ba_qualifying_life_event_base

    union all 

    select * 
    from ba_open_enrollment_base

)

select *
from final