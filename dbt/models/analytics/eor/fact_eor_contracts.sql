{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ["hourly", "eor"]
) }}

with deel_eor_countries as (
    select distinct country
    from {{ active_snapshot('eor_snapshot') }}
    where is_deel = 'true'
),

eor_contract_accruing_deposits as (
    select
        ec.eor_contract_id,
        --i.currency,  -- same as ec.currency below
        --i.payment_currency,
        min(i.created_at) as first_acrrual_deposit_created_at,
        min(i.paid_at) as first_acrrual_deposit_paid_at,
        count(*) as count_accrual_deposits,
        sum(hr.total) as total_acrrual_deposit_paid,
        sum(hr.total / i.conversion_rate) as total_acrrual_deposit_paid_usd
    from 
        {{ ref('base_eor_contracts') }} ec
        join {{ active_snapshot('hourly_report_snapshot') }} hr
            on hr.contract_id = ec.contract_id
            and hr.status = 'paid'
            and (hr.type = 'deposit' or hr.description ilike '%Accrued Severance Deposit%')
        join {{ ref('base_invoices') }} i
            on i.invoice_id = hr.invoice_id
    group by 1
),

active_payroll as (
    select distinct eor_contract_id
    from {{ active_snapshot('eor_payrolls_snapshot') }}
    where 
        current_date() between start_at::date and ends_at::date
),

active_payslips as (
    select
        eor_contract_id,
        count(*) as total_active_payslips,
        sum(iff(status = 'pending_approval', 1, 0)) as total_active_payslips_pending_approval,
        sum(iff(status = 'approved', 1, 0)) as total_active_payslips_approved
    from {{ active_snapshot('eor_payslips_snapshot') }}
    where 
        current_date() between from_date::date and to_date::date
    group by 1
),

invoices_updated as (
    select
        ec.eor_contract_id,
        max(i.updated_at) as latest_invoice_updated_at
    from 
        {{ ref('base_invoices') }} i
        join {{ active_snapshot('eor_contract_snapshot') }} ec
            on ec.contract_id = i.contract_id
    group by 1
),

invoices_updated as (
    select
        ec.eor_contract_id,
        max(i.updated_at) as latest_invoice_updated_at
    from 
        {{ ref('base_invoices') }} i
        join {{ active_snapshot('eor_contract_snapshot') }} ec
            on ec.contract_id = i.contract_id
    where date_trunc('month', i.updated_at) = date_trunc('month', current_date())
    group by 1
),

onhold_profile_notes as (
    select
        pn.profile_id,
        max(coalesce(pn.modified_at, pn.created_at)) as last_onhold_note_created_at
    from {{ ref('fact_profile_notes') }} pn
    where pn.ex_tag = 'ex_onhold'
    group by 1
),

last_profile_note as (
    select
        pn.profile_id,
        max(coalesce(pn.modified_at, pn.created_at)) as last_profile_note_created_at
    from {{ ref('fact_profile_notes') }} pn
    group by 1
),

ammendments_count as (
    select
        ch.contract_id,
        count(*) as ammendments_count
    from {{ ref('fact_contract_statuses_history') }} ch
    where is_quote_ammendment = 1
    group by 1
)

select
    ec.eor_contract_id,
    ec.contract_id,
    ec.employee_contract_id,
    ec.employee_profile_id,
    ec.health_plan_id,
    ec.eor_id,
    ec.eor_profile_id,
    ec.eor_team_id,
    ec.eor_taxdata_id,
    ec.refund_client_method_id,
    -- ec.refund_hourly_report_id,
    ec.updated_at,
    ec.start_end_date_updated_at,
    ec.created_at,
    ec.quote_requested_at,
    ec.quote_responded_at,
    ec.sow_created_at,
    ec.sent_to_client_at,
    ec.sent_to_employee_at,
    ec.start_date,
    ec.effective_date,
    ec.late_start_date,
    coalesce(ec.late_start_date,ec.start_date) as actual_start_date,
    ec.end_date,
    ec.exclusivity_end,
    ec.employment_country,
    ec.employment_state,
    ec.sow_status,
    ec.scope,
    ec.job_title,
    ec.client_email,
    ec.client_name,
    ec.client_country,
    ec.employee_legal_name,
    ec.employee_email,
    ec.employee_address,
    ec.employee_nationality,
    ec.employee_personal_id,
    ec.employment_type,
    ec.employee_qualification,
    ec.bank_info_updated_at,
    ec.bank_info_payload,
    ec.currency,
    ec.first_month_employer_cost,
    ec.first_month_salary,
    ec.employer_cost,
    ec.salary,
    ec.salary_usd,
    ec.signing_bonus,
    ec.signing_bonus_usd,
    ec.deposit_months,
    ec.health_allowance,
    ec.health_insurance_plan_status,
    ec.health_insurance_amount_paid,
    ec.number_of_dependents_on_plan,
    ec.health_insurance_update_at,
    ec.employee_selected_health_plan_id,
    ec.health_insurance_registration_number,
    ec.health_settings,
    ec.health_setting_cover_all,
    ec.health_setting_cover_dependents,
    ec.health_insurance_offer_status,
    ec.health_allowance_realized,
    ec.health_insurance_amount_realized,
    ec.has_work_visa,
    ec.quote,
    ec.management_fee_usd,
    ec.quote_currency,
    ec.management_fee,
    ec.health_benefit,
    ec.variable,
    ec.organization_type,
    ec.holidays_type,
    ec.probation_period_type,
    ec.eor_email,
    ec.eor_name,
    ec.eor_country,
    case
        when deorc.country is not null then 1
        else 0
    end as is_deel_covered_country,
    ec.eor_management_commission,
    ec.eor_payment_due_day,
    ec.eor_type,
    ec.eor_is_deposit_accrual_enabled,
    ec.eor_is_enabled,
    ec.eor_is_internal,
    ec.eor_has_health_insurance,
    ec.eor_has_work_visa,
    ec.first_payroll_lock,
    ec.second_payroll_lock,
    ec.first_payroll_end,
    ec.payroll_cycle_type,
    ec.is_invoice_breakdown_enabled,
    ec.pay_day_type,
    ec.pay_day,
    ec.total_requirements,
    ec.total_non_optional_requirements,
    ec.total_uploaded_files,
    ec.total_non_optional_uploaded_files,
    ec.total_missing_files,
    ec.total_non_optional_missing_files,
    coalesce(ec.first_deposit_created_at, ecad.first_acrrual_deposit_created_at) as first_deposit_created_at,
    ec.first_deposit_due_at,
    coalesce(ec.first_deposit_paid_at, ecad.first_acrrual_deposit_paid_at) as first_deposit_paid_at,
    ec.count_deposits,
    ec.total_deposit_paid,
    ec.total_deposit_paid_usd,
    ecad.total_acrrual_deposit_paid,
    ecad.total_acrrual_deposit_paid_usd,
    ec.deposit_accrual_created_at,
    ec.accrual_total_months,
    ec.accrual_months_left,
    ec.accrual_status,
    ec.step_additional_details,
    ec.step_bank_details,
    ec.step_compliance_docs,
    ec.step_deposit,
    ec.step_sexual_harassment_training,
    ec.step_sign_contract,
    ec.step_sign_up,
    ec.step_signing_bonus,
    ec.is_termination_in_progress,
    ec.ending_type,
    ec.ending_additional_info,
    ec.ending_additional_info['reason'] as ending_info_reason,
    ec.ending_approval_status,
    ec.ending_approved_at,
    ec.end_date_confirmed_at,
    ec.ending_documents_confirmed_at,
    ec.ending_final_payment_confirmed_at,
    ec.termination_requested_at,
    ec.requested_termination_date,
    ec.proof_of_work_status,
    ec.proof_of_work_expiration_date,
    ec.employee_health_plan_enrolled_at,
    -- if salary changes before start date use start date
    iff(ec.salary_effective_at < actual_start_date, actual_start_date, ec.salary_effective_at) as salary_effective_at,
    case
        when date_part('day', invup.latest_invoice_updated_at) >= 15 then 1
        when date_part('day', invup.latest_invoice_updated_at) < 15 then 0
    end as invoice_updated_after_15th,
    case
        when date_part('day', invup.latest_invoice_updated_at) >= 25 then 1
        when date_part('day', invup.latest_invoice_updated_at) < 25 then 0
    end as invoice_updated_after_25th,
    case
        when aproll.eor_contract_id is not null then 1
        else 0
    end as is_active_payroll,
    apslip.total_active_payslips,
    apslip.total_active_payslips_pending_approval,
    apslip.total_active_payslips_approved,
    case
        when datediff('day',ec.created_at,current_date()) > 30 then ' 30 days +'
        else to_char(ec.created_at,'yyyy-mm-dd')
    end as created_date_category,
    ec.health_plan_updated_at,
    ec.health_plan_enrolled_at,
    opn.last_onhold_note_created_at,
    iff(opn.last_onhold_note_created_at is null, false, true) as is_ex_onhold,
    lpn.last_profile_note_created_at,
    aco.ammendments_count
from
    {{ ref('base_eor_contracts') }} ec
    left join {{ active_snapshot('contract_snapshot') }} c
        on c.contract_id = ec.contract_id
    left join deel_eor_countries deorc
        on deorc.country = ec.employment_country
    left join eor_contract_accruing_deposits ecad
        on ecad.eor_contract_id = ec.eor_contract_id
    left join active_payroll aproll
        on aproll.eor_contract_id = ec.eor_contract_id
    left join active_payslips apslip
        on apslip.eor_contract_id = ec.eor_contract_id
    left join invoices_updated invup
        on invup.eor_contract_id = ec.eor_contract_id
    left join onhold_profile_notes opn
        on opn.profile_id = ec.employee_profile_id
    left join last_profile_note lpn
        on lpn.profile_id = ec.employee_profile_id
    left join ammendments_count aco
        on aco.contract_id = c.contract_id
