-- gross_to_net_payroll_report_items.sql

{{
  config(
    materialized = 'view',
    unique_key = 'g2n_report_item_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        g2n_report_item_id,
        g2n_report_id,
        contract_id,
        contract_oid,

        -- Strings
        employee_name,

        -- Numerics
        base_salary,
        gross_pay,
        net_pay,
        employer_cost,
        employer_contribution,
        funding_amount,
        paid_through_deel,
        not_paid_through_deel,
        total_severance_pay,
        eor_ops_severance_payout,
        eor_ops_vacation_accrual_payout,
        remote_working_expenses,
        net_addition,
        expense_reimbursement_not_taxable,
        wage_additions___country_specific,
        eor_ops_employer_contributions,
        bonus___country_specific,
        private_medical_insurance,
        health_and_safety_training,
        _13th_14th_month,
        bonus___other,
        sign_on_bonus,
        bonus_payment,
        taxable_allowance___other,
        allowance___other,
        other_taxes_er,
        er___social_security,
        health__wellness_allowance,
        remote_work_allowance,
        life_insurance_benefit,
        expenses,
        healthcare_benefit_in_kind,
        life_insurance,
        expenses_net,
        notice_pay,
        sales_commission_transaction_bonus,
        allianz_health_ins,
        allianz_life_ins,
        allowance_txb,
        er_rrsp,
        car_allowances,
        fixed_allowance,
        childcare_allowance,
        meal_allowances,
        wfh_allowance,
        allowance,
        child_care_and_education_allowance,
        discretionary_bonus,
        northern_allowance,
        health__wellness_allowance_allowance,
        bik_deduction,
        worker_and_contribution,
        bonus,
        other_wage_additions,
        statutory_bonus,
        gross_deduction,
        phone_allowance_allowance,
        internet_allowance_allowance,
        net_pay_without_expenses,
        vacation_pay_current_month,
        odp_offset,
        other_adjustments,
        vacation_payout,
        allowance_non_taxable,
        g2n_subcategory_pay_rate,
        g2n_gross_deductions,

        -- Booleans
        -- Dates

        -- Timestamps
        created_at,
        updated_at

    from {{ ref('int_g2n_report_items_flattened') }}
)

select *
from final
