{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['daily']
) }}

-- Initial data pulls

with conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate
    from {{ ref('int_forex') }}
    where conversion_date = (select max(conversion_date) from {{ ref('int_forex') }})
),

treasury_entities as (
    select *
    from {{ ref('dim_treasury_deel_entity') }}
    qualify row_number() over (partition by legal_entity_id order by created_at desc) = 1
),

treasury_accounts as (
    select *
    from {{ ref('dim_treasury_account') }}
    where
        account_use = 'Pay Out - EOR'
        and account_status = 'Active'
    qualify row_number() over (partition by treasury_legal_entity_id order by created_at desc) = 1
),

-- Generate date series to join on

dim_date as (
    select
        date_trunc('month', date) as month,
        date as start_date,
        coalesce(lead(date) over (order by date) - interval '1 day', date_trunc('month', current_date()) + interval '2 month' - interval '1 day')
            as end_date
    from {{ ref('dim_date') }}
    where
        date between '2022-01-01' and date_trunc('month', current_date()) + interval '2 month' - interval '1 day'
        and day in (1, 16)
),

-- Contracts

eor_contract_benefits as (
    select
        ecb.eor_contract_id,
        sum(ecb.final_client_contribution) as final_client_contribution,
        sum(ecb.final_employee_contribution) as final_employee_contribution
    from
        {{ ref('fact_eor_contract_benefits') }} as ecb
        left join {{ ref('dim_provider_plans') }} as pp
            on ecb.client_selected_plan_id = pp.provider_plan_id
        left join {{ ref('dim_benefit_providers') }} as bp
            on pp.benefit_provider_id = bp.benefit_provider_id
        left join {{ ref('dim_benefits') }} as ben
            on bp.benefit_id = ben.benefit_id
    where ben.benefit_id = 1  -- 1 is healthcare, 2 is pension
    group by 1
),

contracts as (
    select
        c.contract_id,
        c.contract_oid,
        ec.eor_contract_id,
        c.status,
        ec.employment_country,
        ta.financial_account_id,
        ta.name as financial_account_name,
        c.compensation_currency as currency,
        ec.eor_id,
        eor.payroll_cycle_type,
        coalesce(ec.actual_start_date, c.effective_date)::date as contract_start_date,
        coalesce(term.end_date, c.actual_end_date)::date as contract_end_date,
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
        coalesce(ecb.final_employee_contribution, 0) as employee_healthcare_cost -- monthly
    from
        {{ ref('fact_eor_contracts') }} as ec
        left join {{ ref('int_contracts') }} as c
            on ec.contract_id = c.contract_id
        left join {{ ref('int_contracts') }} as empc
            on ec.employee_contract_id = empc.contract_id
        left join {{ ref('fact_eor_sow') }} as es
            on
                ec.eor_contract_id = es.eor_contract_id
                and es.status = 'ACTIVE'
        -- TODO: join on active period for each SOW
        left join eor_contract_benefits as ecb
            on ec.eor_contract_id = ecb.eor_contract_id
        left join {{ ref('eor_termination_flows') }} as term
            on
                ec.eor_contract_id = term.eor_contract_id
                and term.status != 'CANCELLED'
                and term.cancelled_at is null
        left join conversion as fx
            on c.compensation_currency = fx.to_currency
        left join {{ ref('dim_eors') }} as eor
            on ec.eor_id = eor.eor_id
        left join treasury_entities as tde
            on eor.legal_entity_id = tde.legal_entity_id
        left join treasury_accounts as ta
            on tde.treasury_legal_entity_id = ta.treasury_legal_entity_id
    where
        c.client_signed_at is not null
        and c.contractor_signed_at is not null
        and empc.client_signed_at is not null
        and empc.contractor_signed_at is not null
        and c.status in ('in_progress', 'processing_payment', 'user_cancelled', 'cancelled', 'completed')
    order by c.contract_id
),

-- Hourly Reports

hourly_report_monthly as (
    select
        hr.contract_id,
        date_trunc('month', coalesce(pc.start_at, hr.reported_at, hr.created_at)) as reported_month,  -- changed from hr.reported_at due to invoicing edge effects
        sum(case when hr.type = 'work' and i.invoice_id is not null then coalesce(hr.total, 0) else 0 end) as total_salary,
        sum(case when hr.type = 'employer_cost' and i.invoice_id is not null then coalesce(hr.total, 0) else 0 end) as total_employer_cost,
        sum(case when hr.type = 'management_fee' and i.invoice_id is not null then coalesce(hr.total, 0) else 0 end) as total_management_fee,
        sum(case when hr.type in ('health_allowance', 'health_benefit') then coalesce(hr.total, 0) else 0 end) as total_health_allowance_benefit,
        sum(case when hr.type in ('bonus', 'allowance', 'expense', 'commission') then coalesce(hr.total, 0) else 0 end)
            as total_bonus_allowance_expense,
        sum(case when hr.type in ('severance') then coalesce(hr.total, 0) else 0 end) as total_severance,
        sum(case when hr.type in ('accrued_holiday') then coalesce(hr.total, 0) else 0 end) as total_accrued_holiday,
        sum(case when hr.type in ('pro_rata') then coalesce(hr.total, 0) else 0 end) as total_pro_rata,
        sum(case when hr.type in ('legal_fee') then coalesce(hr.total, 0) else 0 end) as legal_fee,
        sum(case when hr.type in ('offcycle', 'other') then coalesce(hr.total, 0) else 0 end) as total_offycle_other,
        sum(case when hr.type in ('signing_bonus', 'signing_bonus_employer_cost') then coalesce(hr.total, 0) else 0 end)
            as total_signing_bonus_with_employer_cost,
        sum(case when hr.type in ('deduction') then coalesce(hr.total, 0) else 0 end) as total_deduction,
        sum(case when hr.type in ('time_off') then coalesce(hr.total, 0) else 0 end) as total_time_off,
        -- NOT USED, AS PAYIN IS EXCLUDE AND PAYOUT IS SELECT
        -- sum(case when hr.type in ('off_boarding_fee') then coalesce(hr.total, 0) else 0 end) as total_off_boarding_fee,
        -- sum(case when hr.type = 'health_insurance_fee' then coalesce(hr.total, 0) else 0 end) as total_health_insurance_fee,
        -- sum(case when hr.type in ('wework_access', 'hofy_equipment') then coalesce(hr.total, 0) else 0 end) as total_partner_wework_hofy,
        -- sum(case when hr.type in ('vat') then coalesce(hr.total, 0) else 0 end) as total_vat,
        -- sum(case when hr.type in ('deposit') then coalesce(hr.total, 0) else 0 end) as total_deposit,
        -- sum(case when hr.type in ('refund', 'deposit_refund') then coalesce(hr.total, 0) else 0 end) as total_refunds,
        -- Aggregations
        sum(case when hr.type in ('work', 'employer_cost', 'management_fee') then coalesce(hr.total, 0) else 0 end) as total_payin_recurr,
        sum(case when hr.type not in ('work', 'employer_cost', 'management_fee') then coalesce(hr.total, 0) else 0 end)
        -- contract has these details so coalesce later
        - total_signing_bonus_with_employer_cost
        - total_severance
        - total_health_allowance_benefit
        - legal_fee
            as total_payin_non_recurr,
        sum(case when hr.type in ('work', 'employer_cost') then coalesce(hr.total, 0) else 0 end) as total_payout_recurr,
        total_health_allowance_benefit
        -- removed those where contract has the details
        + total_bonus_allowance_expense
        + total_accrued_holiday
        + total_pro_rata
        + total_offycle_other
        + total_deduction
        + total_time_off as total_payout_non_recurr,
        total_payout_non_recurr + total_payout_recurr as total_payout
    from
        {{ ref('fact_hourly_report') }} as hr
        left join {{ ref('fact_payment_cycle') }} as pc
            on hr.payment_cycle_id = pc.payment_cycle_id
        left join {{ ref('fact_invoices') }} as i
            on
                hr.invoice_id = i.invoice_id
                and i.status in ('preprocessing', 'pending', 'processing', 'paid')
                and i.type not in ('EOR_DEPOSIT', 'CREDIT_NOTE', 'REFUND_STATEMENT')
                and i.issued_at between '2022-01-01' and date_trunc('month', current_date()) + interval '2 month' - interval '1 day'
                and (
                    i.description not ilike 'off-cycle invoice%'
                    or i.description is null
                )
    where
        hr.status in ('approved', 'pending', 'processing', 'paid')
        and hr.total > 0
        and coalesce(pc.start_at, hr.reported_at, hr.created_at) between '2022-01-01' and date_trunc('month', current_date())
        + interval '2 month'
        - interval '1 day'
    group by 1, 2
    order by 1
),

hourly_report_bimonthly as (
    select
        hr.contract_id,
        case
            when
                date_part('day', coalesce(pc.start_at, hr.reported_at, hr.created_at)) <= 15
                then date_trunc('month', coalesce(pc.start_at, hr.reported_at, hr.created_at))
            else date_trunc('month', coalesce(pc.start_at, hr.reported_at, hr.created_at)) + interval '15 day'
        end as reported_cycle,
        sum(case when hr.type = 'work' and i.invoice_id is not null then coalesce(hr.total, 0) else 0 end) as total_salary,
        sum(case when hr.type = 'employer_cost' and i.invoice_id is not null then coalesce(hr.total, 0) else 0 end) as total_employer_cost,
        sum(case when hr.type = 'management_fee' and i.invoice_id is not null then coalesce(hr.total, 0) else 0 end) as total_management_fee,
        sum(case when hr.type in ('health_allowance', 'health_benefit') then coalesce(hr.total, 0) else 0 end) as total_health_allowance_benefit,
        sum(case when hr.type in ('bonus', 'allowance', 'expense', 'commission') then coalesce(hr.total, 0) else 0 end)
            as total_bonus_allowance_expense,
        sum(case when hr.type in ('severance') then coalesce(hr.total, 0) else 0 end) as total_severance,
        sum(case when hr.type in ('accrued_holiday') then coalesce(hr.total, 0) else 0 end) as total_accrued_holiday,
        sum(case when hr.type in ('pro_rata') then coalesce(hr.total, 0) else 0 end) as total_pro_rata,
        sum(case when hr.type in ('legal_fee') then coalesce(hr.total, 0) else 0 end) as legal_fee,
        sum(case when hr.type in ('offcycle', 'other') then coalesce(hr.total, 0) else 0 end) as total_offycle_other,
        sum(case when hr.type in ('signing_bonus', 'signing_bonus_employer_cost') then coalesce(hr.total, 0) else 0 end)
            as total_signing_bonus_with_employer_cost,
        sum(case when hr.type in ('deduction') then coalesce(hr.total, 0) else 0 end) as total_deduction,
        sum(case when hr.type in ('time_off') then coalesce(hr.total, 0) else 0 end) as total_time_off,
        -- NOT USED, AS PAYIN IS EXCLUDE AND PAYOUT IS SELECT
        -- sum(case when hr.type in ('off_boarding_fee') then coalesce(hr.total, 0) else 0 end) as total_off_boarding_fee,
        -- sum(case when hr.type = 'health_insurance_fee' then coalesce(hr.total, 0) else 0 end) as total_health_insurance_fee,
        -- sum(case when hr.type in ('wework_access', 'hofy_equipment') then coalesce(hr.total, 0) else 0 end) as total_partner_wework_hofy,
        -- sum(case when hr.type in ('vat') then coalesce(hr.total, 0) else 0 end) as total_vat,
        -- sum(case when hr.type in ('deposit') then coalesce(hr.total, 0) else 0 end) as total_deposit,
        -- sum(case when hr.type in ('refund', 'deposit_refund') then coalesce(hr.total, 0) else 0 end) as total_refunds,
        -- Aggregations
        sum(case when hr.type in ('work', 'employer_cost', 'management_fee') then coalesce(hr.total, 0) else 0 end) as total_payin_recurr,
        sum(case when hr.type not in ('work', 'employer_cost', 'management_fee') then coalesce(hr.total, 0) else 0 end)
        -- contract has these details so coalesce later
        - total_signing_bonus_with_employer_cost
        - total_severance
        - total_health_allowance_benefit
        - legal_fee
            as total_payin_non_recurr,
        sum(case when hr.type in ('work', 'employer_cost') then coalesce(hr.total, 0) else 0 end) as total_payout_recurr,
        total_health_allowance_benefit
        -- removed those where contract has the details
        + total_bonus_allowance_expense
        + total_accrued_holiday
        + total_pro_rata
        + total_offycle_other
        + total_deduction
        + total_time_off as total_payout_non_recurr,
        total_payout_non_recurr + total_payout_recurr as total_payout
    from
        {{ ref('fact_hourly_report') }} as hr
        left join {{ ref('fact_payment_cycle') }} as pc
            on hr.payment_cycle_id = pc.payment_cycle_id
        left join {{ ref('fact_invoices') }} as i
            on
                hr.invoice_id = i.invoice_id
                and i.status in ('preprocessing', 'pending', 'processing', 'paid')
                and i.type not in ('EOR_DEPOSIT', 'CREDIT_NOTE', 'REFUND_STATEMENT')
                and i.issued_at between '2022-01-01' and date_trunc('month', current_date()) + interval '2 month' - interval '1 day'
                and (
                    i.description not ilike 'off-cycle invoice%'
                    or i.description is null
                )
    where
        hr.status in ('approved', 'pending', 'processing', 'paid')
        and hr.total > 0
        and coalesce(pc.start_at, hr.reported_at, hr.created_at) between '2022-01-01' and date_trunc('month', current_date())
        + interval '2 month'
        - interval '1 day'
    group by 1, 2
    order by 1
),

-- Invoices

invoices as (
    select
        i.contract_id,
        date_trunc('month', i.issued_at) as issued_at_month,
        sum(case
            when i.type not in ('EOR_DEPOSIT', 'CREDIT_NOTE', 'REFUND_STATEMENT')
                then coalesce(round(i.amount, 2), 0)
        end) as total_amount,
        sum(case
            when i.type in ('EOR_DEPOSIT', 'CREDIT_NOTE', 'REFUND_STATEMENT')
                then coalesce(round(i.amount, 2), 0)
        end) as total_amount_refund
    from
        {{ ref('fact_eor_contracts') }} as ec
        left join {{ ref('int_contracts') }} as c
            on ec.contract_id = c.contract_id
        left join {{ ref('int_contracts') }} as empc
            on ec.employee_contract_id = empc.contract_id
        left join {{ ref('fact_invoices') }} as i
            on c.contract_id = i.contract_id
            -- TODO: join on active period for each SOW
    where
        c.client_signed_at is not null
        and c.contractor_signed_at is not null
        and empc.client_signed_at is not null
        and empc.contractor_signed_at is not null
        and i.status in ('preprocessing', 'pending', 'processing', 'paid')
        and i.issued_at between '2022-01-01' and date_trunc('month', current_date()) + interval '2 month' - interval '1 day'
        and (
            i.description not ilike 'off-cycle invoice%'
            or i.description is null
        )
    group by 1, 2
    order by 1, 2 desc
),
-- Payrolls

payrolls as (
    select
        c.contract_id,
        case
            when date_part('day', prr.pay_cycle_end) <= 15 then date_trunc('month', prr.pay_cycle_end) + interval '14 day'
            else last_day(prr.pay_cycle_end)
        end as reported_cycle,
        sum(coalesce(prr.net_payment, 0)) as total_net_payment,
        sum(coalesce(prr.pay_period_salary, 0)) as total_pay_period_salary
    from
        {{ ref('stg_deel_public_eor__payroll_report_rows') }} as prr
        left join {{ ref('stg_deel_public_eor__payroll_reports') }} as pr
            on prr.payroll_report_id = pr.id
        inner join {{ ref('int_contracts') }} as c
            on prr.contract_oid = c.contract_oid
    where
        (
            pr.icp_id not in (6, 77)
            or pr.icp_id is null
        )
        and c.contract_type = 'eor'
        and prr.pay_cycle_end between '2022-01-01' and date_trunc('month', current_date()) + interval '2 month' - interval '1 day'
    group by 1, 2
)

select
    dd.month,
    dd.start_date,
    dd.end_date,
    c.contract_id,
    c.contract_oid,
    c.eor_contract_id,
    c.employment_country,
    c.currency,
    c.financial_account_id,
    c.financial_account_name,
    c.eor_id,
    c.payroll_cycle_type,
    c.contract_start_date,
    c.contract_end_date,
    -- CONTRACTS
    iff(dd.month = date_trunc('month', c.contract_start_date), c.first_month_salary, c.monthly_salary) as contract_monthly_salary,
    iff(dd.month = date_trunc('month', c.contract_start_date), c.first_month_employer_cost, c.employer_cost) as contract_employer_cost,
    iff(dd.month = date_trunc('month', c.contract_start_date), c.signing_bonus, 0) as contract_signing_bonus,
    coalesce(c.management_fee_usd_converted, c.management_fee) as contract_management_fee,
    c.health_benefit,
    iff(dd.month = date_trunc('month', c.contract_end_date), c.severance_amount, 0) as contract_severance_amount,
    iff(dd.month = date_trunc('month', c.contract_end_date), c.legal_fee_amount, 0) as contract_legal_fee_amount,
    c.client_healthcare_cost,
    c.employee_healthcare_cost,
    hrmon.total_payin_non_recurr as total_payin_non_recurr_in,
    hrbimon.total_payin_non_recurr as total_payin_non_recurr_out,
    case
        -- Starts and ends in the same month
        when date_trunc('month', c.contract_start_date) = date_trunc('month', c.contract_end_date)
            then round(
                (datediff('day', c.contract_start_date, c.contract_end_date) + 1)
                / (datediff('day', dd.month, last_day(dd.month)) + 1), 2
            )
        -- Starts that month
        when date_trunc('month', c.contract_start_date) = dd.month
            then round(
                (datediff('day', c.contract_start_date, last_day(dd.month)) + 1)
                / (datediff('day', dd.month, last_day(dd.month)) + 1), 2
            )
        -- Ends that month
        when date_trunc('month', c.contract_end_date) = dd.month
            then round(
                (datediff('day', dd.month, c.contract_end_date) + 1)
                / (datediff('day', dd.month, last_day(dd.month)) + 1), 2
            )
        else 1
    end as prorata_multiplier,
    -- INVOICES
    -- Salary
    coalesce(hrmon1.total_salary, 0) + coalesce(hrmon2.total_salary, 0) + coalesce(hrmon3.total_salary, 0) as total_salary_last_3_months,
    iff(hrmon1.total_salary > 0, 1, 0)
    + iff(hrmon2.total_salary > 0, 1, 0)
    + iff(hrmon3.total_salary > 0, 1, 0) as total_salary_notnull_last_3_months,
    round(iff(total_salary_notnull_last_3_months = 0, null, total_salary_last_3_months / total_salary_notnull_last_3_months), 2)
        as total_salary_prediction,
    -- Employer Cost
    coalesce(hrmon1.total_employer_cost, 0)
    + coalesce(hrmon2.total_employer_cost, 0)
    + coalesce(hrmon3.total_employer_cost, 0) as total_employer_cost_last_3_months,
    iff(hrmon1.total_employer_cost > 0, 1, 0)
    + iff(hrmon2.total_employer_cost > 0, 1, 0)
    + iff(hrmon3.total_employer_cost > 0, 1, 0) as total_employer_cost_notnull_last_3_months,
    round(
        iff(total_employer_cost_notnull_last_3_months = 0, null, total_employer_cost_last_3_months / total_employer_cost_notnull_last_3_months), 2
    ) as total_employer_cost_prediction,
    -- Management fee
    coalesce(hrmon1.total_management_fee, 0)
    + coalesce(hrmon2.total_management_fee, 0)
    + coalesce(hrmon3.total_management_fee, 0) as management_fee_last_3_months,
    iff(hrmon1.total_management_fee > 0, 1, 0)
    + iff(hrmon2.total_management_fee > 0, 1, 0)
    + iff(hrmon3.total_management_fee > 0, 1, 0) as management_fee_notnull_last_3_months,
    round(iff(management_fee_notnull_last_3_months = 0, null, management_fee_last_3_months / management_fee_notnull_last_3_months), 2)
        as management_fee_prediction,
    -- Deposit + Refund
    i0.total_amount_refund as total_deposit_refund,
    -- PAYIN
    case
        when date_part('day', dd.start_date) = 16 then i0.total_amount
        else 0
    end as invoice_payin_amount_current_month,
    case
        when date_part('day', dd.start_date) = 16
            then
                (prorata_multiplier * coalesce(nullifzero(hrmon.total_salary), total_salary_prediction))
                + (prorata_multiplier * coalesce(nullifzero(hrmon.total_employer_cost), total_employer_cost_prediction))
                + coalesce(nullifzero(hrmon.total_management_fee), management_fee_prediction)
                + coalesce(nullifzero(hrmon.total_signing_bonus_with_employer_cost), contract_signing_bonus)
                + coalesce(nullifzero(hrmon.total_severance), contract_severance_amount)
                + coalesce(nullifzero(hrmon.legal_fee), contract_legal_fee_amount)
                + coalesce(nullifzero(hrmon.total_health_allowance_benefit), c.client_healthcare_cost)
                + coalesce(hrmon.total_payin_non_recurr, 0)
        else 0
    end as invoice_payin_pred_current_month,
    case
        when date_part('day', dd.start_date) = 16
            then
                (prorata_multiplier * coalesce(nullifzero(hrmon.total_salary), contract_monthly_salary))
                + (prorata_multiplier * coalesce(nullifzero(hrmon.total_employer_cost), contract_employer_cost))
                + coalesce(nullifzero(hrmon.total_management_fee), contract_management_fee)
                + coalesce(nullifzero(hrmon.total_signing_bonus_with_employer_cost), contract_signing_bonus)
                + coalesce(nullifzero(hrmon.total_severance), contract_severance_amount)
                + coalesce(nullifzero(hrmon.legal_fee), contract_legal_fee_amount)
                + coalesce(nullifzero(hrmon.total_health_allowance_benefit), c.client_healthcare_cost)
                + coalesce(hrmon.total_payin_non_recurr, 0)
        else 0
    end as contract_payin_pred_current_month,
    case
        when invoice_payin_amount_current_month > 0 then invoice_payin_amount_current_month
        when invoice_payin_pred_current_month > 0 then invoice_payin_pred_current_month
        when contract_payin_pred_current_month > 0 then contract_payin_pred_current_month
    end as payin_amount_forecast_without_deposit_refund,
    payin_amount_forecast_without_deposit_refund + total_deposit_refund as payin_amount_forecast,
    case
        when invoice_payin_amount_current_month > 0 then 'invoice actual'
        when invoice_payin_pred_current_month > 0 then 'invoice prediction'
        when contract_payin_pred_current_month > 0 then 'contract prediction'
        else 'undefined'
    end as payin_forecast_type,
    -- PAYOUT
    case
        when c.payroll_cycle_type = 'MONTHLY' and date_part('day', dd.start_date) = 16
            then hrmon.total_payout
        when c.payroll_cycle_type = 'MONTHLY' and date_part('day', dd.start_date) != 16
            then 0
        when c.payroll_cycle_type = 'BIMONTHLY'
            then hrbimon.total_payout
        else 0
    end as invoice_payout_amount_current_month,
    case
        when c.payroll_cycle_type = 'MONTHLY' and date_part('day', dd.start_date) = 16
            then
                (prorata_multiplier * coalesce(nullifzero(hrmon.total_salary), total_salary_prediction))
                + (prorata_multiplier * coalesce(nullifzero(hrmon.total_employer_cost), total_employer_cost_prediction))
                + coalesce(nullifzero(hrmon.total_signing_bonus_with_employer_cost), contract_signing_bonus)
                + coalesce(nullifzero(hrmon.total_severance), contract_severance_amount)
                + coalesce(nullifzero(hrmon.total_health_allowance_benefit), c.client_healthcare_cost)
                + coalesce(hrmon.total_payout_non_recurr, 0)
        when c.payroll_cycle_type = 'MONTHLY' and date_part('day', dd.start_date) != 16
            then 0
        when c.payroll_cycle_type = 'BIMONTHLY'
            then
                (prorata_multiplier * coalesce(nullifzero(hrmon.total_salary), total_salary_prediction) / 2)
                + (prorata_multiplier * coalesce(nullifzero(hrmon.total_employer_cost), total_employer_cost_prediction) / 2)
                + coalesce(nullifzero(hrbimon.total_signing_bonus_with_employer_cost), contract_signing_bonus)
                + coalesce(nullifzero(hrbimon.total_severance), contract_severance_amount)
                + coalesce(nullifzero(hrbimon.legal_fee), contract_legal_fee_amount)
                + coalesce(nullifzero(hrbimon.total_health_allowance_benefit), c.client_healthcare_cost)
                + coalesce(hrbimon.total_payout_non_recurr, 0)
        else 0
    end::numeric(38, 2) as invoice_payout_pred_current_month,
    case
        when c.payroll_cycle_type = 'MONTHLY' and date_part('day', dd.start_date) = 16
            then
                (prorata_multiplier * coalesce(nullifzero(hrmon.total_salary), contract_monthly_salary))
                + (prorata_multiplier * coalesce(nullifzero(hrmon.total_employer_cost), contract_employer_cost))
                + coalesce(nullifzero(hrmon.total_signing_bonus_with_employer_cost), contract_signing_bonus)
                + coalesce(nullifzero(hrmon.total_severance), contract_severance_amount)
                + coalesce(nullifzero(hrmon.total_health_allowance_benefit), c.client_healthcare_cost)
                + coalesce(hrmon.total_payout_non_recurr, 0)
        when c.payroll_cycle_type = 'MONTHLY' and date_part('day', dd.start_date) != 16
            then 0
        when c.payroll_cycle_type = 'BIMONTHLY'
            then
                (prorata_multiplier * coalesce(nullifzero(hrmon.total_salary), contract_monthly_salary) / 2)
                + (prorata_multiplier * coalesce(nullifzero(hrmon.total_employer_cost), contract_employer_cost) / 2)
                + coalesce(nullifzero(hrbimon.total_signing_bonus_with_employer_cost), contract_signing_bonus)
                + coalesce(nullifzero(hrbimon.total_severance), contract_severance_amount)
                + coalesce(nullifzero(hrbimon.total_health_allowance_benefit), c.client_healthcare_cost)
                + coalesce(hrbimon.total_payout_non_recurr, 0)
        else 0
    end::numeric(38, 2) as contract_payout_pred_current_month,
    case
        when invoice_payout_amount_current_month > 0 then invoice_payout_amount_current_month
        when invoice_payout_pred_current_month > 0 then invoice_payout_pred_current_month
        when contract_payout_pred_current_month > 0 then contract_payout_pred_current_month
    end as payout_amount_forecast,
    case
        when invoice_payout_amount_current_month > 0 then 'invoice actual'
        when invoice_payout_pred_current_month > 0 then 'invoice prediction'
        when contract_payout_pred_current_month > 0 then 'contract prediction'
        else 'undefined'
    end as payout_forecast_type,
    -- Net payments
    coalesce(p1.total_net_payment, 0) + coalesce(p2.total_net_payment, 0) + coalesce(p3.total_net_payment, 0) as net_payment_last_3_months,
    iff(p1.total_net_payment > 0, 1, 0)
    + iff(p2.total_net_payment > 0, 1, 0)
    + iff(p3.total_net_payment > 0, 1, 0) as net_payment_notnull_last_3_months,
    round(iff(net_payment_notnull_last_3_months = 0, null, net_payment_last_3_months / net_payment_notnull_last_3_months), 2)
        as net_payment_pred_current_month,
    -- Net to gross
    p0.total_net_payment / payout_amount_forecast as net_to_gross,
    lag(net_to_gross, 2) over (partition by c.contract_id order by dd.start_date) as net_to_gross_1_month_ago,
    lag(net_to_gross, 4) over (partition by c.contract_id order by dd.start_date) as net_to_gross_2_months_ago,
    lag(net_to_gross, 6) over (partition by c.contract_id order by dd.start_date) as net_to_gross_3_months_ago,
    coalesce(net_to_gross_1_month_ago, 0)
    + coalesce(net_to_gross_2_months_ago, 0)
    + coalesce(net_to_gross_3_months_ago, 0) as net_to_gross_last_3_months,
    iff(net_to_gross_1_month_ago > 0, 1, 0)
    + iff(net_to_gross_2_months_ago > 0, 1, 0)
    + iff(net_to_gross_3_months_ago > 0, 1, 0) as net_to_gross_notnull_last_3_months,
    round(iff(net_to_gross_notnull_last_3_months = 0, null, net_to_gross_last_3_months / net_to_gross_notnull_last_3_months), 2)
        as net_to_gross_pred_current_month,
    -- NET PAYMENT
    p0.total_net_payment as net_payment_amount_current_month,
    case
        when p0.total_net_payment > 0 then p0.total_net_payment
        when payout_amount_forecast > 0 and net_to_gross <= 0.9 then payout_amount_forecast * net_to_gross
        when payout_amount_forecast > 0 and net_to_gross_pred_current_month <= 0.9 then payout_amount_forecast * net_to_gross_pred_current_month
        when
            payout_amount_forecast > 0 and net_payment_pred_current_month > 0 and net_payment_pred_current_month <= (payout_amount_forecast * 0.9)
            then net_payment_pred_current_month
        else payout_amount_forecast * 0.65
    end as net_payout_employee,
    case
        when p0.total_net_payment > 0 then 'payroll actual'
        when payout_amount_forecast > 0 and net_to_gross <= 0.9 then 'net to gross'
        when payout_amount_forecast > 0 and net_to_gross_pred_current_month <= 0.9 then 'net to gross prediction'
        when net_payment_pred_current_month > 0 and net_payment_pred_current_month <= (payout_amount_forecast * 0.9) then 'net payment prediction'
        else '0.65'
    end as net_payout_employee_type,
    payout_amount_forecast - net_payout_employee as net_payout_remaining
from
    dim_date as dd
    left join contracts as c
        on
            dd.end_date >= c.contract_start_date
            and (
                dd.start_date <= c.contract_end_date
                or c.contract_end_date is null
            )
    left join hourly_report_monthly as hrmon
        on
            c.contract_id = hrmon.contract_id
            and dd.month = hrmon.reported_month
    left join hourly_report_monthly as hrmon1
        on
            c.contract_id = hrmon1.contract_id
            and hrmon1.reported_month + interval '1 month' = dd.month
    left join hourly_report_monthly as hrmon2
        on
            c.contract_id = hrmon2.contract_id
            and hrmon2.reported_month + interval '2 month' = dd.month
    left join hourly_report_monthly as hrmon3
        on
            c.contract_id = hrmon3.contract_id
            and hrmon3.reported_month + interval '3 month' = dd.month
    left join hourly_report_bimonthly as hrbimon
        on
            c.contract_id = hrbimon.contract_id
            and hrbimon.reported_cycle between dd.start_date and dd.end_date
    left join payrolls as p0
        on
            c.contract_id = p0.contract_id
            and p0.reported_cycle between dd.start_date and dd.end_date
    left join payrolls as p1
        on
            c.contract_id = p1.contract_id
            and p1.reported_cycle + interval '1 month' between dd.start_date and dd.end_date
    left join payrolls as p2
        on
            c.contract_id = p2.contract_id
            and p2.reported_cycle + interval '2 month' between dd.start_date and dd.end_date
    left join payrolls as p3
        on
            c.contract_id = p3.contract_id
            and p3.reported_cycle + interval '3 month' between dd.start_date and dd.end_date
    left join invoices as i0
        on
            c.contract_id = i0.contract_id
            and dd.month = i0.issued_at_month
order by 2 desc, 4
