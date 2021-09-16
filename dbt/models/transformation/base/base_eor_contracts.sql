{{ config(
    materialized = "table",
    schema = "base",
    tags = ["eor"]
) }}

with pivoted_onboarding_steps as (
    select
        eor_contract_id,
        max(case when name = 'additional_details' then status end) as additional_details,
        max(case when name = 'bank_details' then status end) as bank_details,
        max(case when name = 'compliance_docs' then status end) as compliance_docs,
        max(case when name = 'sexual_harassment_training' then status end) as sexual_harassment_training,
        max(case when name = 'sign_contract' then status end) as sign_contract,
        max(case when name = 'sign_up' then status end) as sign_up
    from {{ ref('public_eor_onboarding_steps') }}
    group by 1
),

grouped_deposits as (
    select
        eor_contract_id,
        min(created_at) as first_deposit_created_at,
        min(due) as first_deposit_due_at,
        max(updated_at) as updated_at,
        count(*) as count_deposits
    from {{ ref('public_eor_deposits') }}
    group by 1

)

select
    ec.id, 
    ec.contract_id, 
    ec.employee_contract_id, 
    ec.employee_profile_id, 
    ec.health_plan_id,
    eor.profile_id as eor_profile_id,
    eor.team_id as eor_team_id,
    eor.eor_taxdata_id,
    edr.hourly_report_id as refund_hourly_report_id,
    greatest(ec.updated_at, es.updated_at, hp.updated_at, ed.updated_at, eda.updated_at, edr.updated_at) as updated_at,
    ec.created_at as created_at, 
    ec.quote_requested_at,
    ec.quote_responded_at,
    es.created_at as sow_created_at,
    es.sent_to_client_at,
    es.sent_to_employee_at,
    coalesce(ec.start_date, es.start_date) as start_date,  -- ec.start_date subset of es.start_date
    es.effective_date,
    es.late_start_date,
    es.end_date,
    ec.exclusivity_end,
    ec.employment_country, 
    ec.employment_state,
    es.status as sow_status,
    c.created_at as contract_created_at,
    c.contract_status,
    c.effective_date as contract_effective_at,
    c.completed_at as contract_completed_at,
    es.scope,
    es.job_title,
    es.employee_legal_name,
    es.employee_email,
    es.employee_address,
    es.employee_nationality,
    es.employee_personal_id,
    es.employment_type,
    es.employee_qualification,
    c.currency as currency,
    ec.first_month_employer_cost, 
    ec.first_month_salary, 
    es.employer_cost,
    es.salary,
    ec.signing_bonus,
    ec.deposit_months, 
    ec.has_work_visa, 
    ec.quote,
    es.management_fee_usd,
    eor.quote_currency as quote_currency,
    es.management_fee,
    es.health_benefit,
    es.variable,
    es.organisation_type,
    es.holidays_type,
    es.probation_period_type,
    eor.country as eor_country,
    eor.management_comission as eor_management_comission,
    eor.payment_due_day as eor_payment_due_day,
    eor.is_affiliate as eor_is_affiliate,
    eor.is_deel as eor_is_deel,
    eor.is_deposit_accrual_enabled as eor_is_deposit_accrual_enabled,
    eor.is_enabled as eor_is_enabled,
    eor.is_internal as eor_is_internal,
    eor.has_health_insurance as eor_has_health_insurance,
    eor.has_work_visa as eor_has_work_visa,
    hp.created_at as health_provider_created_at,
    hp.name as health_provider,
    hp.home_page_url as health_provider_url,
    ed.first_deposit_created_at ,
    ed.first_deposit_due_at,
    ed.count_deposits,
    eda.created_at as deposit_accrual_created_at,  -- accruals are however only tracked as deposits when complete, need to derive from hourly_report
    eda.total_months as accrual_total_months,
    eda.months_left as accrual_months_left,
    eda.status as accrual_status,
    edr.created_at as refund_created_at,
    edr.refunded_at,
    edr.months_accrued,
    edr.months_refunded,
    edr.amount_refunded,
    pos.additional_details,
    pos.bank_details,
    pos.compliance_docs,
    pos.sexual_harassment_training,
    pos.sign_contract,
    pos.sign_up
from 
    {{ ref('public_eor_contracts') }} ec
    left join {{ ref('public_eor_sow') }} es
        on es.eor_contract_id = ec.id
        and es.status = 'active'
    left join {{ ref('public_contracts') }} c
        on c.id = ec.contract_id and c.contract_type = 'eor'
    left join {{ ref('public_eors') }} eor
        on eor.id = ec.eor_id
    left join {{ ref('public_health_providers') }} hp
        on hp.id = eor.health_provider_id
    left join grouped_deposits ed
        on ed.eor_contract_id = ec.id
    left join {{ ref('public_eor_deposit_accruals') }} eda
        on eda.eor_contract_id = ec.id
    left join {{ ref('public_eor_deposit_refunds') }} edr
         on edr.eor_contract_id = ec.id
    left join pivoted_onboarding_steps pos
        on pos.eor_contract_id = ec.id
