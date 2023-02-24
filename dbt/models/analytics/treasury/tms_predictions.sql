{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "treasury",
    tags = ['daily'] 
) }}

with conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate
    from {{ ref('int_forex') }}
    where conversion_date = (select max(conversion_date) from {{ ref('int_forex') }})
),

adjustments as (
    select
        eor_contract_id,
        sum(amount) as total_adjustments
    from {{ ref('stg_deel_eor_experience__eor_adjustment_requests') }}
    where 
        status != 'DECLINED'
        and date_trunc('month', coalesce(reviewed_at, created_at)) = date_trunc('month', current_date)
    group by 1
),

eor_contract_benefits as (
    select ecb.*
    from 
        {{ ref('fact_eor_contract_benefits') }} ecb
        left join {{ ref('dim_provider_plans') }} pp
            on ecb.client_selected_plan_id = pp.provider_plan_id
        left join {{ ref('dim_benefit_providers') }} bp
            on pp.benefit_provider_id = bp.benefit_provider_id
        left join {{ ref('dim_benefits') }} ben
            on bp.benefit_id = ben.benefit_id
    where ben.benefit_id = 1  -- 1 is healthcare, 2 is pension
),

contracts as (
    select
        c.contract_id,
        c.contract_oid,
        c.status,
        ec.employment_country,
        c.currency,
        coalesce(ec.actual_start_date, c.effective_date) as contract_start_date,
        coalesce(term.end_date, c.completed_at) as contract_end_date,
        round(coalesce(ec.first_month_salary, 0), 2) as first_month_salary,
        round(coalesce(ec.first_month_employer_cost, 0), 2) as first_month_employer_cost,
        round(coalesce(ec.signing_bonus, 0), 2) as signing_bonus,
        round(coalesce(es.salary, ec.salary, 0), 2) as annual_salary,
        round(coalesce(es.salary, ec.salary, 0) / 12, 2) as monthly_salary,
        round(coalesce(es.management_fee, ec.management_fee, 0), 2) as management_fee,
        round(coalesce(es.management_fee_usd, ec.management_fee_usd, 0) * fx.fx_rate, 2) as management_fee_usd_converted, -- we now bill based local conversion of $500 USD
        round(coalesce(es.employer_cost, ec.employer_cost, 0), 2) as employer_cost,
        round(coalesce(es.health_benefit, ec.health_benefit, 0), 2) as health_benefit,
        round(coalesce(es.annual_variable_compensation, ec.annual_variable_compensation, 0), 2) as annual_variable_compensation,
        coalesce(term.severance_amount, 0) as severance_amount,
        coalesce(term.legal_fee_amount, 0) as legal_fee_amount,
        coalesce(ecb.final_client_contribution, 0) as client_healthcare_cost,
        coalesce(ecb.final_employee_contribution, 0) as employee_healthcare_cost, -- monthly
        coalesce(adj.total_adjustments, 0) as total_adjustments
    from 
        {{ ref('fact_eor_contracts') }} ec 
        left join {{ ref('fact_contracts') }} c 
            on ec.contract_id = c.contract_id
        left join {{ ref('fact_contracts') }} empc 
            on ec.employee_contract_id = empc.contract_id
        left join {{ ref('fact_eor_sow') }} es
            on ec.eor_contract_id = es.eor_contract_id
            and es.status = 'ACTIVE'
            -- TODO: join on active period for each SOW
        left join eor_contract_benefits ecb
            on ec.eor_contract_id = ecb.eor_contract_id
        left join {{ ref('fact_eor_terminations') }} term
            on ec.eor_contract_id = term.eor_contract_id
            and term.status != 'CANCELLED'
        left join conversion fx
            on c.currency = fx.to_currency
        left join adjustments adj
            on ec.eor_contract_id = adj.eor_contract_id
    where
        c.client_signed_at is not null
        and c.contractor_signed_at is not null
        and empc.client_signed_at is not null
        and empc.contractor_signed_at is not null
        and c.status in ('in_progress', 'processing_payment', 'user_cancelled', 'cancelled', 'completed')
        and contract_start_date <= last_day(current_date())
        and (contract_end_date >= date_trunc('month', current_date()) -- if it's 2023-01-01 00:00:00 we need to get the severance for the current month (jan)
            or contract_end_date is null)   -- remove contract if past terminated month
    order by c.contract_id
),

hourly_report as (
    select
        hr.invoice_id,
        sum(case when hr.type = 'work' then hr.total else 0 end) as total_salary,
        sum(case when hr.type = 'employer_cost' then hr.total else 0 end) as total_employer_cost,
        sum(case when hr.type = 'management_fee' then hr.total else 0 end) as total_management_fee,
        sum(case when hr.type in ('health_allowance', 'health_benefit') then hr.total else 0 end) as total_health_allowance_beneift,
        sum(case when hr.type = 'health_insurance_fee' then hr.total else 0 end) as total_health_insurance_fee,
        sum(case when hr.type in ('bonus', 'allowance', 'expense', 'commission') then hr.total else 0 end) as total_bonus_allowance_expense,
        sum(case when hr.type in ('severance', 'accrued_holiday', 'off_boarding_fee', 'pro_rata') then hr.total else 0 end) as total_termination_severance_accrued_holiday_offboarding_prorata,
        sum(case when hr.type in ('offcycle', 'other') then hr.total else 0 end) as total_offycle_other,
        sum(case when hr.type in ('signing_bonus', 'signing_bonus_employer_cost') then hr.total else 0 end) as total_signing_bonus_with_employer_cost,
        sum(case when hr.type in ('deduction') then hr.total else 0 end) as total_deduction,
        sum(case when hr.type in ('time_off') then hr.total else 0 end) as total_time_off,
        sum(case when hr.type in ('wework_access', 'hofy_equipment') then hr.total else 0 end) as total_partner_wework_hofy,
        sum(case when hr.type in ('vat') then hr.total else 0 end) as total_vat,
        coalesce(total_salary, 0)
            + coalesce(total_employer_cost, 0)
            + coalesce(total_management_fee, 0) as total_payin_recurr,
        coalesce(total_salary, 0)
            + coalesce(total_employer_cost, 0)
            + coalesce(total_health_allowance_beneift, 0)
            + coalesce(total_bonus_allowance_expense, 0)
            + coalesce(total_termination_severance_accrued_holiday_offboarding_prorata, 0)
            + coalesce(total_offycle_other, 0)
            + coalesce(total_signing_bonus_with_employer_cost, 0)
            + coalesce(total_deduction, 0)
            + coalesce(total_time_off, 0) as total_payout
    from 
        {{ ref('fact_hourly_report') }} hr
        join {{ ref('fact_invoices') }} i
            on hr.invoice_id = i.invoice_id
    where i.type not in ('EOR_DEPOSIT', 'CREDIT_NOTE', 'REFUND_STATEMENT', 'EOR_TERMINATION_OFFCYCLE')
        and i.issued_at is not null
        and i.status in ('preprocessing', 'pending', 'processing', 'paid')
        and i.issued_at >= date_trunc('month', current_date() - interval '3 month')
    group by 1
    order by 1
),

invoices as (
    select 
        i.contract_id,
        date_trunc('month', i.issued_at) as invoice_issue_month,
        i.currency,
        round(sum(i.amount), 2) as total_amount,
        round(sum(hr.total_payin_recurr), 2) as total_payin_recurr,
        round(sum(hr.total_management_fee), 2) as total_management_fee,
        round(sum(hr.total_payout), 2) as total_payout
    from
        {{ ref('fact_eor_contracts') }} ec
        left join {{ ref('fact_contracts') }} c
            on ec.contract_id = c.contract_id
        left join {{ ref('fact_contracts') }} empc
            on ec.employee_contract_id = empc.contract_id
        left join {{ ref('fact_invoices') }} i
            on c.contract_id = i.contract_id
            -- TODO: join on active period for each SOW
        left join hourly_report hr
            on i.invoice_id = hr.invoice_id
    where 
        c.client_signed_at is not null
        and c.contractor_signed_at is not null
        and empc.client_signed_at is not null
        and empc.contractor_signed_at is not null
        and i.type not in ('EOR_DEPOSIT', 'CREDIT_NOTE', 'REFUND_STATEMENT', 'EOR_TERMINATION_OFFCYCLE')
        and i.issued_at is not null
        and i.status in ('preprocessing', 'pending', 'processing', 'paid')
        and i.issued_at >= date_trunc('month', current_date() - interval '3 month')
    group by 1,2,3
    order by 1, 2 desc
),

payroll_base as ( -- get unique report by contract_oid and pay_cycle
    select 
        c.contract_id,
        prr.*
    from 
        {{ ref('stg_deel_public_eor__payroll_report_rows') }} prr
        left join {{ ref('stg_deel_public_eor__payroll_reports') }} pr 
            on pr.id = prr.payroll_report_id
        left join {{ ref('fact_contracts') }} c
            on prr.contract_oid = c.contract_oid
    where 
        (pr.icp_id not in (6, 77) 
            or pr.icp_id is null)
        and c.contract_type = 'eor'
        and prr.employee_country is not null
        and prr.payroll_currency is not null
    qualify row_number() over (partition by prr.contract_oid, prr.pay_cycle_start order by prr.created_at desc) = 1
),

payrolls as (
    select 
        contract_id,
        date_trunc('month', pay_cycle_start) as month, 
        sum(coalesce(net_payment, 0)) as total_net_payment,
        sum(coalesce(pay_period_salary, 0)) as total_pay_period_salary,
        -- Totals
        sum(coalesce(allowance, 0)) as total_allowance,
        sum(coalesce(bonus, 0)) as total_bonus,
        sum(coalesce(employee_pension_contribution, 0)) as total_employee_pension_contribution,
        sum(coalesce(expense, 0)) as total_expense,
        -- 	sum(health_insurance_dependents) as total_health_insurance_dependents,
        sum(coalesce(off_cycle, 0)) as total_off_cycle,
        sum(coalesce(signing_bonus, 0)) as total_signing_bonus,
        -- Liabilities
        sum(coalesce(employer_contributions, 0)) as total_employer_contributions,
        -- 	sum(health_allowance) as total_health_allowance,
        -- 	allowance subset of health_benefit
        sum(coalesce(health_benefit, 0)) as total_health_benefit,
        sum(coalesce(pension, 0)) as total_pension,
        -- Terminations
        sum(coalesce(severance_amount, 0)) as total_severance_amount,
        -- 	sum(vacation_allowance) as total_vacation_allowance,
        sum(coalesce(vacation_accrual_payout, 0)) as total_vacation_accrual_payout,
        sum(coalesce(severance_payout, 0)) as total_severance_payout,
        round(total_pay_period_salary + 
            total_allowance +
            total_bonus + 
            total_expense + 
            total_off_cycle + 
            total_signing_bonus + 
            total_employer_contributions + 
            total_health_benefit + 
            total_severance_amount + 
            total_vacation_accrual_payout + 
            total_severance_payout, 2)
            as total_payroll_payout
    from
        payroll_base
    group by 1,2
    order by 1, 2 desc
)

select
    c.contract_id,
    c.contract_oid,
    c.employment_country,
    c.currency,
    date_trunc('month', current_date()) as current_month,
    c.contract_start_date,
    c.contract_end_date,
    -- Contracts
    iff(current_month = date_trunc('month', c.contract_start_date), c.first_month_salary, c.monthly_salary) as contract_monthly_salary,
    iff(current_month = date_trunc('month', c.contract_start_date), c.first_month_employer_cost, c.employer_cost) as contract_employer_cost,
    iff(current_month = date_trunc('month', c.contract_start_date), c.signing_bonus, 0) as contract_signing_bonus,
    coalesce(c.management_fee_usd_converted, c.management_fee) as contract_management_fee,
    c.health_benefit,
    iff(current_month = date_trunc('month', c.contract_end_date), c.severance_amount, 0) as contract_severance_amount,
    iff(current_month = date_trunc('month', c.contract_end_date), c.legal_fee_amount, 0) as contract_legal_fee_amount,
    c.client_healthcare_cost,
    c.employee_healthcare_cost,
    c.total_adjustments,
    case 
        when date_trunc('month', c.contract_start_date) = date_trunc('month', c.contract_end_date)
            then round(
                    (datediff('day', c.contract_start_date, c.contract_end_date) + 1) / 
                    (datediff('day', date_trunc('month', current_date()), last_day(current_date())) + 1), 2)
        when date_trunc('month', c.contract_start_date) = date_trunc('month', current_date())
            then round(
                    (datediff('day', c.contract_start_date, last_day(current_date())) + 1) / 
                    (datediff('day', date_trunc('month', current_date()), last_day(current_date())) + 1), 2)
        when date_trunc('month', c.contract_end_date) = date_trunc('month', current_date())
            then round(
                    (datediff('day', date_trunc('month', current_date()), c.contract_end_date) + 1) /
                    (datediff('day', date_trunc('month', current_date()), last_day(current_date())) + 1), 2)
        else 1
    end as prorata_multiplier,
    -- Payrolls
    p0.total_payroll_payout,
    -- Invoices
    i0.total_amount as invoice_payin_amount_current_month,
    p0.total_payroll_payout + contract_management_fee as payroll_payin_amount_current_month,
    coalesce(i1.total_payin_recurr, 0) + coalesce(i2.total_payin_recurr, 0) + coalesce(i3.total_payin_recurr, 0) as invoice_payin_amount_last_3_months,
    iff(i1.total_payin_recurr is null, 0, 1) + iff(i2.total_payin_recurr is null, 0, 1) + iff(i3.total_payin_recurr is null, 0, 1) as invoice_payin_notnull_last_3_months,
    coalesce(i1.total_management_fee, 0) + coalesce(i2.total_management_fee, 0) + coalesce(i3.total_management_fee, 0) as management_fee_last_3_months,
    iff(i1.total_management_fee is null, 0, 1) + iff(i2.total_management_fee is null, 0, 1) + iff(i3.total_management_fee is null, 0, 1) as management_fee_notnull_last_3_months,
    prorata_multiplier * round(iff(invoice_payin_notnull_last_3_months = 0, null, invoice_payin_amount_last_3_months / invoice_payin_notnull_last_3_months), 2) +
        round(iff(management_fee_notnull_last_3_months = 0, null, management_fee_last_3_months / management_fee_notnull_last_3_months), 2) +
        contract_signing_bonus +
        contract_severance_amount +
        contract_legal_fee_amount +
        c.total_adjustments + 
        c.client_healthcare_cost
        as invoice_payin_pred_current_month,
    prorata_multiplier * (contract_monthly_salary + contract_employer_cost) + 
        contract_management_fee +
        contract_signing_bonus +
        contract_severance_amount +
        contract_legal_fee_amount +
        c.total_adjustments + 
        c.client_healthcare_cost
        as contract_payin_pred_current_month,
    coalesce(
        iff(invoice_payin_amount_current_month = 0, null, invoice_payin_amount_current_month), 
        iff(payroll_payin_amount_current_month = 0, null, payroll_payin_amount_current_month),
        iff(invoice_payin_pred_current_month = 0, null, invoice_payin_pred_current_month),
        contract_payin_pred_current_month
    ) as payin_amount_forecast,
    case
        when invoice_payin_amount_current_month is not null then 'invoice actual'
        when payroll_payin_amount_current_month is not null then 'payroll actual'
        when invoice_payin_pred_current_month is not null then 'invoice prediction'
        when contract_payin_pred_current_month is not null then 'contract prediction'
        else 'undefined'
    end as payin_forecast_type,
    i0.total_payout as invoice_payout_amount_current_month,
    p0.total_payroll_payout as payroll_payout_amount_current_month,
    coalesce(i1.total_payin_recurr, 0) + coalesce(i2.total_payin_recurr, 0) + coalesce(i3.total_payin_recurr, 0) as invoice_payout_amount_last_3_months,
    iff(i1.total_payin_recurr is null, 0, 1) + iff(i2.total_payin_recurr is null, 0, 1) + iff(i3.total_payin_recurr is null, 0, 1) as invoice_payout_notnull_last_3_months,
    coalesce(p1.total_net_payment, 0) + coalesce(p2.total_net_payment, 0) + coalesce(p3.total_net_payment, 0) as net_payment_last_3_months,
    iff(p1.total_net_payment is null, 0, 1) + iff(p2.total_net_payment is null, 0, 1) + iff(p3.total_net_payment is null, 0, 1) as net_payment_notnull_last_3_months,
    round(iff(net_payment_notnull_last_3_months = 0, null, net_payment_last_3_months / net_payment_notnull_last_3_months), 2) as net_payment_pred_current_month,
    prorata_multiplier * round(iff(invoice_payin_notnull_last_3_months = 0, null, invoice_payin_amount_last_3_months / invoice_payin_notnull_last_3_months), 2) + 
        contract_signing_bonus +
        contract_severance_amount +
        c.total_adjustments + 
        c.client_healthcare_cost
        as invoice_payout_pred_current_month,
    prorata_multiplier * (contract_monthly_salary + contract_employer_cost) + 
        contract_signing_bonus +
        contract_severance_amount +
        c.total_adjustments + 
        c.client_healthcare_cost
        as contract_payout_pred_current_month,
    coalesce(
        iff(invoice_payout_amount_current_month = 0, null, invoice_payout_amount_current_month),
        iff(payroll_payout_amount_current_month = 0, null, payroll_payout_amount_current_month), 
        iff(invoice_payout_pred_current_month = 0, null, invoice_payout_pred_current_month), 
        contract_payout_pred_current_month
    ) as payout_amount_forecast,
    case
        when invoice_payout_amount_current_month is not null then 'invoice actual'
        when payroll_payout_amount_current_month is not null then 'payroll actual'
        when invoice_payout_pred_current_month is not null then 'invoice prediction'
        when contract_payout_pred_current_month is not null then 'contract prediction'
        else 'undefined'
    end as payout_forecast_type,
    case 
        when p0.total_net_payment > 0 and payout_amount_forecast > 0
            then p0.total_net_payment / payout_amount_forecast
        when i1.total_payin_recurr > 0 and i1.total_management_fee > 0 and p1.total_net_payment > 0
            then p1.total_net_payment / (i1.total_payin_recurr +
                i1.total_management_fee + 
                contract_signing_bonus +
                contract_severance_amount +
                c.total_adjustments + 
                c.client_healthcare_cost)
        when i2.total_payin_recurr > 0 and i2.total_management_fee > 0 and p2.total_net_payment > 0
            then p2.total_net_payment / (i2.total_payin_recurr +
                i2.total_management_fee + 
                contract_signing_bonus +
                contract_severance_amount +
                c.total_adjustments + 
                c.client_healthcare_cost)
        when i3.total_payin_recurr > 0 and i3.total_management_fee > 0 and p3.total_net_payment > 0
            then p3.total_net_payment / (i3.total_payin_recurr +
                i3.total_management_fee + 
                contract_signing_bonus +
                contract_severance_amount +
                c.total_adjustments + 
                c.client_healthcare_cost)
    end as net_to_gross,
    coalesce(
        iff(p0.total_net_payment = 0, null, p0.total_net_payment),
        iff(net_to_gross > 0.9, null, payout_amount_forecast * net_to_gross), 
        iff(net_payment_pred_current_month > (payout_amount_forecast * 0.9), null, net_payment_pred_current_month),
        payout_amount_forecast * 0.65
    ) as net_payout_employee,
    case
        when p0.total_net_payment is not null then 'payroll actual'
        when payout_amount_forecast is not null and net_to_gross <= 0.9 then 'net to gross'
        when net_payment_pred_current_month <= (payout_amount_forecast * 0.9) then 'net payment average'
        else '0.65'
    end as net_payout_employee_type,
    payout_amount_forecast - net_payout_employee as net_payout_remaining

from
    contracts c
    left join payrolls p0
        on c.contract_id = p0.contract_id
        and p0.month = date_trunc('month', current_date())
    left join payrolls p1
        on c.contract_id = p1.contract_id
        and p1.month = date_trunc('month', current_date() - interval '1 month')
    left join payrolls p2
        on c.contract_id = p2.contract_id
        and p2.month = date_trunc('month', current_date() - interval '2 month')
    left join payrolls p3
        on c.contract_id = p3.contract_id
        and p3.month = date_trunc('month', current_date() - interval '3 month')
    left join invoices i0
        on c.contract_id = i0.contract_id
        and i0.invoice_issue_month = date_trunc('month', current_date())
    left join invoices i1
        on c.contract_id = i1.contract_id
        and i1.invoice_issue_month = date_trunc('month', current_date() - interval '1 month')
    left join invoices i2
        on c.contract_id = i2.contract_id
        and i2.invoice_issue_month = date_trunc('month', current_date() - interval '2 month') 
    left join invoices i3
        on c.contract_id = i3.contract_id
        and i3.invoice_issue_month = date_trunc('month', current_date() - interval '3 month') 
order by 1 desc