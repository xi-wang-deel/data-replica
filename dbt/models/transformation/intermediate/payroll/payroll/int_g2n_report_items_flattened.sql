-- int_g2n_report_items_flattened

{{
  config(
    materialized = 'incremental',
    transient = false,
    unique_key = 'g2n_report_item_id',
    schema = 'payroll',
    tags = ['hourly'],
    on_schema_change = 'sync_all_columns',
    post_hook = [
    "
    delete
    from {{this}} as t1
    where not exists (
        select 1
        from {{ ref('stg_deel_public__g2n_report_items') }} as t2
        where t1.g2n_report_item_id = t2.g2n_report_item_id
        );
    "
]
  )
}}

/* add below the numerical fields to be extracted from json field 'data' */
{%- set data_numerical_fields =
    [
        'Base Salary', 'Net Salary', 'Employer Contribution',
        'Employer Cost', 'Funding Amount', 'Gross Pay',
        'Net Pay', 'Paid Through Deel', 'Not paid through Deel',
        'Total Severance Pay', 'EOR-Ops Current Pay Cycle Base Salary',
        'EOR-Ops Severance Payout', 'EOR-Ops Net Salary',
        'EOR-Ops Vacation Accrual Payout', 'EOR-Ops Employer Contributions',
        'Total Taxes', 'Total Wage Additions',
        'Net Addition','Remote Working Expenses', 'Bonus - country specific',
        'Expense Reimbursement (not taxable)', 'Wage additions - country specific',
        'GROSS',
        'Private Medical Insurance', 'Health and Safety Training', '13th/14th Month',
        'Bonus - Other', 'Sign-on Bonus', 'Bonus Payment', 'Taxable allowance - other',
        'Allowance - Other', 'Other Taxes ER', 'ER - Social Security',
        'Health & Wellness Allowance', 'Remote Work Allowance', 'Life insurance benefit',
        'Expenses', 'Healthcare Benefit in Kind', 'Life Insurance', 'Other Allowances',
        'Expenses (Net)', 'Notice Pay', 'Sales Commission/Transaction Bonus',
        'Allianz Health Ins', 'Allianz Life Ins', 'ALLOWANCE_TXB', 'ER_RRSP',
        'Car Allowances', 'Fixed Allowance', 'Childcare allowance',
        'Meal Allowances', 'BIK Deduction (Only for BIKs included in Gross Pay)',
        'EE - Income Tax', 'EE - Pension/Retirement', 'EE - Cash Advance',
        'EE - Private Health Insurance', 'EE - Garnishment', 'EE - Taxes other',
        'EE - Social Security', 'EE - Dental Insurance', 'EE - State/Province/Region Tax',
        'EE - Supplemental Health Insurance', 'WFH Allowance', 'Allowance', 'Child Care and Education Allowance',
        'Discretionary Bonus', '13th Salary Advance', 'Severance - 13th/14th Month Prorated',
        'Northern allowance', 'Annual Bonus', 'Bonus monthly', 'Bonus quarterly',
        'Incentive Payment Plan', 'Health & Wellness Allowance (Allowance)',
        'Other wage additions', 'STATUTORY BONUS', 'Gross Deduction',
        'Car Allowance (Allowance)', 'Phone Allowance (Allowance)', 'Internet Allowance (Allowance)',
        '4900 13th Salary', 'Net Pay (Without Expenses)', 'Vacation Pay (Current month)',
        'ODP Offset', 'Monthly gross salary- regular work', '7200 EE Social Security',
        'Other Adjustments', 'Vacation Payout', 'Allowance % - non-taxable', 'Vacation pay',
        'Severance payout', '13th Salary', 'Maternity Leave Pay', 'Position of Trust',
        'Gross Deduction - Other', 'Leave Deductions', 'Salary net deductions',
        'Sick Leave - Deduction', '13th Salary Advance on Vacations',
        'On-call Pay', 'Overtime Pay', 'Final pay for paid vacation days not used',
        'Final pay for saved vacation days not used', 'Final pay vacation earned this qualifying year',
        'Final pay vacation variable parts current year', 'Vacation Pay Variable Parts',
        'Vacation pay 12% directly on salary', 'Salary Sacrifice Pension', 'Salary part of month',
        'Advance Vacation Deduction', 'Backdated Salary', 'Net Deduction',
        'Sales Commission', 'Vacation Leave Payout', 'Unpaid Leave - Deduction',
        'Ex-gratia', 'Sick allowance', 'Performance Bonus', 'PTO Payout',
        'Hourly pay', 'Annual leave', 'Time Off Payout'
    ]
-%}

-- total hours = hours paid | need to me renamed
/* add below the string fields to be extracted from json field 'data' */
{%- set data_string_fields =
    ['Employee Name']
-%}

/* The following CTEs are following the DRY principle.
    If you want to add more dimensions in the final CTE from the JSON data fields, add them to the "data_numerical_fields" set for numerical fields
     or the "data_string_fields" set for string fields.

   ONLY CHANGE THE CODE BELOW IF YOU NEED TO CHANGE THE LOGIC FOR TRANSFORMING THE FIELDS
*/

/* get the values in 'numerical_fields' and create the field names.
    The set will be used in CTEs to clean and transform numerical data fields  */
{% set numerical_column_names = [] %}
{% for field in data_numerical_fields %}
    {% set new_field = field.lower()
        .replace(' ', '_')
        .replace('-', '_')
        .replace('/', '_')
        .replace('(', '')
        .replace(')', '')
        .replace('&', '')
        .replace('%', '')
    %}
    {% if field[0].isdigit() %}
        {% set new_field = '_' + new_field %}
    {% endif %}
    {% do numerical_column_names.append(new_field) %}
{% endfor %}

/* get the values in 'string_fields' and create the field names to show in final cte.
    The 'contract_id' is actually the 'contract_oid' field
 */
{% set string_column_names = [] %}
{% for field in data_string_fields %}
    {% set new_field = field.lower().replace(' ', '_').replace('-', '_') %}
    {% do string_column_names.append(new_field) %}
{% endfor %}

/* Pulling data from staging model */
with g2n_items_source as (
    select * from {{ ref('int_g2n_report_item_enriched') }} as g2n --noqa
    {% if is_incremental() %}
        where g2n.fivetran_synced_at::date >= (select max(this.fivetran_synced_at::date) from {{ this }} as this) --noqa
    {% endif %}
),

/* -----
    Start of CTEs to clean and standardize numerical fields from json 'data' field.
    The structure of data JSON field is not standardized and it changes depending on the type of payroll, the country, the type of contract, and other unmapped factors.
    There are values with the "$" sign, with a comma separating decimals, a period separating decimals and a period or comma separating thousands.

    The following CTEs clean up and standardize the numeric fields for downstream use in numeric format (22.2),
        with periods separating decimals and no periods or commas separating thousands.

    Some examples of values such as $1000.00 | 1,000,000.00 | 1,000.00 are stored as 1000.00 | 1000000.00 | 1000.00
-----  */

/* remove '$' signal and remove period not used as decimal separator */
numerical_fields_transformed as (
    select
        g2n_report_item_id,
    {% for field in data_numerical_fields %}
        {% set new_field = field.lower()
            .replace(' ', '_')
            .replace('-', '_')
            .replace('/', '_')
            .replace('(', '')
            .replace(')', '')
            .replace('&', '')
            .replace('%', '')
        %}
        {% if field[0].isdigit() %}
            {% set new_field = '_' + new_field %}
        {% endif %}
        replace(
            case
                /* Check if there are two or more periods in the value,
                        which indicates that it is not used to separate decimals
                     */
                when regexp_count(data['{{ field }}']::variant, '\\.') >= 2 --if the value has 2 or more periods it is because it is separating thousands, eg 1.000.000
                    then replace(data['{{ field }}']::variant, '.', '')
                else data['{{ field }}']::variant
            end,
            '$', ''
        ) as {{ new_field }}
        {% if not loop.last %},{% endif %} --noqa
    {% endfor %}
    from g2n_items_source
),

/* replace comma by period to be the decimal separator and remove other commas */
numerical_fields_transformed_no_commas as (
    select
        g2n_report_item_id,
    {% for field in numerical_column_names %}
        replace(
            case
                when {{ field }} like '%,%' and charindex(',', reverse({{ field }})) = 3 -- changing the decimal separator to be period instead of comma
                    then replace({{ field }}, ',', '.')
                else {{ field }}
            end,
            ',', ''
        ) as {{ field }}
        {% if not loop.last %},{% endif %} --noqa
    {% endfor %}
    from numerical_fields_transformed
),

/* cast the cleaned numerical fields to be numerical format */
casted_numerical_fields as (
    select
        g2n_report_item_id,
    {% for field in numerical_column_names %}
        try_cast({{ field }} as number(22, 2)) as {{ field }}
        {% if not loop.last %},{% endif %} --noqa
    {% endfor %}
    from numerical_fields_transformed_no_commas
),

/* -----
End of CTEs to clean and standardize numerical fields from json 'data' field
-----  */

/* Casting string fields to be string format, removing trailing whitespace
    and renaming according to set rules
*/
string_fields_transformed as (
    select
        g2n_report_item_id,
    {% for field in data_string_fields %}
        rtrim(data['{{ field }}']::string, ' ') as {{ string_column_names[loop.index0] }}
        {% if not loop.last %},{% endif %} --noqa
    {% endfor %}
    from g2n_items_source
),

/* -----
End of CTEs to clean and standardize string fields from json 'data' field
-----  */

all_transformed_fields as (
    select
        g2ni.g2n_report_item_id,
        g2ni.contract_oid,

        -- string transformed fields
        {% for field in string_column_names %}
            string.{{ field }}
            {% if not loop.last %},{% endif %} --noqa
        {% endfor %},

        -- numerical transformed fields
    {% for field in numerical_column_names %}
        numerical.{{ field }}
        {% if not loop.last %},{% endif %} --noqa
    {% endfor %}

    from g2n_items_source as g2ni
        left join casted_numerical_fields as numerical
            on g2ni.g2n_report_item_id = numerical.g2n_report_item_id
        left join string_fields_transformed as string
            on g2ni.g2n_report_item_id = string.g2n_report_item_id
),

coalescing_transformed_fields as (
    select
        g2n_report_item_id,
        contract_oid,
        employee_name,
        -- two field for the same number, one for EOR cycles and one for PEO and GP
        coalesce(monthly_gross_salary__regular_work, eor_ops_current_pay_cycle_base_salary, base_salary) as base_salary,
        -- some cycles have 'total_wage_additions' as gross pay
        coalesce(gross_pay, total_wage_additions) as gross_pay,
        coalesce(net_pay, net_salary, eor_ops_net_salary) as net_pay,
        eor_ops_employer_contributions,
        employer_contribution,
        funding_amount,
        eor_ops_severance_payout,
        total_severance_pay,
        eor_ops_vacation_accrual_payout,
        not_paid_through_deel,
        paid_through_deel,
        employer_cost,
        remote_working_expenses,
        net_addition,
        expense_reimbursement_not_taxable,
        wage_additions___country_specific,
        bonus___country_specific,
        private_medical_insurance,
        health_and_safety_training,
        bonus___other,
        sign_on_bonus,
        bonus_payment,
        taxable_allowance___other,
        coalesce(allowance___other, other_allowances) as allowance___other, --South Africa only has other_allowances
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
        car_allowance_allowance,
        fixed_allowance,
        childcare_allowance,
        meal_allowances,
        wfh_allowance,
        allowance,
        child_care_and_education_allowance,
        health__wellness_allowance_allowance,
        discretionary_bonus,
        northern_allowance,
        bik_deduction_only_for_biks_included_in_gross_pay as bik_deduction,
        annual_bonus,
        bonus_monthly,
        bonus_quarterly,
        incentive_payment_plan,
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
        vacation_pay,
        allowance____non_taxable,
        severance_payout,
        _13th_salary,
        maternity_leave_pay,
        position_of_trust,
        gross_deduction___other,
        leave_deductions,
        salary_net_deductions,
        sick_leave___deduction,
        _13th_salary_advance_on_vacations,
        on_call_pay,
        overtime_pay,
        final_pay_for_paid_vacation_days_not_used,
        final_pay_for_saved_vacation_days_not_used,
        final_pay_vacation_earned_this_qualifying_year,
        final_pay_vacation_variable_parts_current_year,
        vacation_pay_variable_parts,
        vacation_pay_12_directly_on_salary,
        salary_sacrifice_pension,
        salary_part_of_month,
        advance_vacation_deduction,
        backdated_salary,
        net_deduction,
        sales_commission,
        vacation_leave_payout,
        unpaid_leave___deduction,
        ex_gratia,
        sick_allowance,
        performance_bonus,
        pto_payout,
        hourly_pay,
        annual_leave,
        time_off_payout

    from all_transformed_fields
),

worker_and_contributions as (
    select
        g2n_report_item_id,
        -- worker and contribution field
        coalesce(ee___income_tax, 0)
        + coalesce(ee___pension_retirement, 0)
        + coalesce(ee___cash_advance, 0)
        + coalesce(ee___private_health_insurance, 0)
        + coalesce(ee___garnishment, 0)
        + coalesce(ee___taxes_other, 0)
        + coalesce(ee___social_security, 0)
        + coalesce(ee___dental_insurance, 0)
        + coalesce(ee___state_province_region_tax, 0)
        + coalesce(ee___supplemental_health_insurance, 0)
        + coalesce(_7200_ee_social_security, 0)
            as worker_and_contribution
    from all_transformed_fields
),

thirteenth as (
    select
        g2n_report_item_id,
        coalesce(_13th_14th_month, 0)
        + coalesce(_13th_salary_advance, 0)
        + coalesce(severance___13th_14th_month_prorated, 0)
        + coalesce(_4900_13th_salary, 0)
        + coalesce(_13th_salary, 0)
        + coalesce(_13th_salary_advance_on_vacations, 0)
            as _13th_14th_month
    from all_transformed_fields
),

bonuses as (
    -- for  now only adding the russia bonus to avoid creating more fields for it. Adding old bonuses to cte soon after investigating impacting in data change
    select
        g2n_report_item_id,
        coalesce(annual_bonus, 0)
        + coalesce(bonus_monthly, 0)
        + coalesce(bonus_quarterly, 0)
        + coalesce(incentive_payment_plan, 0)
        + coalesce(sales_commission, 0)
        + coalesce(sales_commission_transaction_bonus, 0)
        + coalesce(performance_bonus, 0)
            as bonus
    from all_transformed_fields
),

vacation_payouts as (
    select
        g2n_report_item_id,
        coalesce(vacation_payout, 0)
        + coalesce(vacation_pay, 0)
        + coalesce(final_pay_for_paid_vacation_days_not_used, 0)
        + coalesce(final_pay_for_saved_vacation_days_not_used, 0)
        + coalesce(final_pay_vacation_earned_this_qualifying_year, 0)
        + coalesce(final_pay_vacation_variable_parts_current_year, 0)
        + coalesce(vacation_pay_variable_parts, 0)
        + coalesce(vacation_pay_12_directly_on_salary, 0)
        + coalesce(vacation_leave_payout, 0)
        + coalesce(time_off_payout, 0)
            as vacation_payout
    from all_transformed_fields
),

g2n_subcategory_pay_rate as (
    select
        g2n_report_item_id,
        coalesce(maternity_leave_pay, 0)
        + coalesce(salary_part_of_month, 0)
        + coalesce(annual_leave, 0)
            as g2n_subcategory_pay_rate
    from all_transformed_fields
),

other_wage_additions as (
    select
        g2n_report_item_id,
        coalesce(position_of_trust, 0)
        + coalesce(other_wage_additions, 0)
        + coalesce(on_call_pay, 0)
        + coalesce(overtime_pay, 0)
        + coalesce(remote_work_allowance, 0)
        + coalesce(sick_allowance, 0)
        + coalesce(car_allowances, 0)
        + coalesce(car_allowance_allowance, 0)
        + coalesce(taxable_allowance___other, 0)
        + coalesce(pto_payout, 0)
            as other_wage_additions
    from all_transformed_fields
),

g2n_gross_deductions as (
    select
        g2n_report_item_id,
        (
            coalesce(gross_deduction___other, 0)
            + coalesce(leave_deductions, 0)
            + coalesce(sick_leave___deduction, 0)
            + coalesce(salary_sacrifice_pension, 0)
            + coalesce(advance_vacation_deduction, 0)
            + coalesce(net_deduction, 0)
            + coalesce(unpaid_leave___deduction, 0)
        ) * -1
            as g2n_gross_deductions
    from all_transformed_fields
),

g2n_severance as (
    select
        g2n_report_item_id,
        coalesce(ex_gratia, 0)
        + coalesce(notice_pay, 0)
        + coalesce(severance_payout, 0)
            as severance
    from all_transformed_fields
),

other_pay_rate_components as (
    select
        g2n_report_item_id,
        coalesce(hourly_pay, 0)
        + coalesce(gross, 0) -- gross pay for India
            as other_pay_rates
    from all_transformed_fields
),

final as (
    select
        -- IDs
        g2ni.g2n_report_item_id,
        g2ni.g2n_report_id,
        g2ni.contract_id,
        g2n_report.payroll_event_external_id,

        -- Strings
        ctf.contract_oid,
        ctf.employee_name,

        -- Numerics
        coalesce(ctf.base_salary, 0) as base_salary,
        coalesce(ctf.gross_pay, 0) as gross_pay,
        coalesce(ctf.net_pay, 0) as net_pay,
        coalesce(ctf.employer_cost, 0) as employer_cost,
        coalesce(ctf.employer_contribution, 0) as employer_contribution,
        coalesce(ctf.funding_amount, 0) as funding_amount,
        coalesce(ctf.eor_ops_severance_payout, ctf.severance_payout, 0) as eor_ops_severance_payout,
        coalesce(ctf.total_severance_pay, 0) as total_severance_pay,
        coalesce(ctf.eor_ops_vacation_accrual_payout, 0) as eor_ops_vacation_accrual_payout,
        coalesce(ctf.not_paid_through_deel, 0) as not_paid_through_deel,
        coalesce(ctf.paid_through_deel, 0) as paid_through_deel,
        coalesce(ctf.remote_working_expenses, 0) as remote_working_expenses,
        coalesce(ctf.net_addition, 0) as net_addition,
        coalesce(ctf.expense_reimbursement_not_taxable, 0) as expense_reimbursement_not_taxable,
        coalesce(ctf.wage_additions___country_specific, 0) as wage_additions___country_specific,
        coalesce(ctf.eor_ops_employer_contributions, 0) as eor_ops_employer_contributions,
        coalesce(ctf.bonus___country_specific, 0) as bonus___country_specific,
        coalesce(ctf.private_medical_insurance, 0) as private_medical_insurance,
        coalesce(ctf.health_and_safety_training, 0) as health_and_safety_training,
        coalesce(thirteenth._13th_14th_month, 0) as _13th_14th_month,
        coalesce(ctf.bonus___other, 0) as bonus___other,
        coalesce(ctf.sign_on_bonus, 0) as sign_on_bonus,
        coalesce(ctf.bonus_payment, 0) as bonus_payment,
        coalesce(ctf.allowance___other, 0) as allowance___other,
        coalesce(ctf.other_taxes_er, 0) as other_taxes_er,
        coalesce(ctf.er___social_security, 0) as er___social_security,
        coalesce(ctf.health__wellness_allowance, 0) as health__wellness_allowance,
        coalesce(ctf.remote_work_allowance, 0) as remote_work_allowance,
        coalesce(ctf.life_insurance_benefit, 0) as life_insurance_benefit,
        coalesce(ctf.expenses, 0) as expenses,
        coalesce(ctf.healthcare_benefit_in_kind, 0) as healthcare_benefit_in_kind,
        coalesce(ctf.life_insurance, 0) as life_insurance,
        coalesce(ctf.expenses_net, 0) as expenses_net,
        coalesce(ctf.notice_pay, 0) as notice_pay,
        coalesce(ctf.allianz_health_ins, 0) as allianz_health_ins,
        coalesce(ctf.allianz_life_ins, 0) as allianz_life_ins,
        coalesce(ctf.allowance_txb, 0) as allowance_txb,
        coalesce(ctf.er_rrsp, 0) as er_rrsp,
        coalesce(ctf.fixed_allowance, 0) as fixed_allowance,
        coalesce(ctf.childcare_allowance, 0) as childcare_allowance,
        coalesce(ctf.meal_allowances, 0) as meal_allowances,
        coalesce(ctf.wfh_allowance, 0) as wfh_allowance,
        coalesce(ctf.allowance, 0) as allowance,
        coalesce(ctf.child_care_and_education_allowance, 0) as child_care_and_education_allowance,
        coalesce(ctf.discretionary_bonus, 0) as discretionary_bonus,
        coalesce(ctf.northern_allowance, 0) as northern_allowance,
        coalesce(ctf.bik_deduction, 0) as bik_deduction,
        coalesce(wtc.worker_and_contribution, 0) as worker_and_contribution,
        coalesce(bonuses.bonus, 0) as bonus,
        coalesce(ctf.health__wellness_allowance_allowance, 0) as health__wellness_allowance_allowance,
        coalesce(other_wage_additions.other_wage_additions, 0) as other_wage_additions,
        coalesce(ctf.statutory_bonus, 0) as statutory_bonus,
        coalesce(ctf.gross_deduction, 0) as gross_deduction,
        coalesce(ctf.phone_allowance_allowance, 0) as phone_allowance_allowance,
        coalesce(ctf.internet_allowance_allowance, 0) as internet_allowance_allowance,
        coalesce(ctf.net_pay_without_expenses, 0) as net_pay_without_expenses,
        coalesce(ctf.vacation_pay_current_month, 0) as vacation_pay_current_month,
        coalesce(ctf.odp_offset, 0) as odp_offset,
        coalesce(ctf.other_adjustments, 0) as other_adjustments,
        coalesce(vacation_payouts.vacation_payout, 0) as vacation_payout,
        coalesce(ctf.allowance____non_taxable, 0) as allowance_non_taxable,
        coalesce(g2n_subcategory_pay_rate.g2n_subcategory_pay_rate, 0) as g2n_subcategory_pay_rate,
        coalesce(g2n_gross_deductions.g2n_gross_deductions, 0) as g2n_gross_deductions,
        coalesce(ctf.backdated_salary, 0) as backdated_salary,
        coalesce(g2n_severance.severance, 0) as severance,
        coalesce(other_pay_rate_components.other_pay_rates, 0) as other_pay_rates,

        -- Booleans

        -- Dates

        -- Timestamps
        g2ni.created_at,
        g2ni.updated_at,
        g2ni.fivetran_synced_at

    from g2n_items_source as g2ni
        left join coalescing_transformed_fields as ctf
            on g2ni.g2n_report_item_id = ctf.g2n_report_item_id
        left join {{ ref('stg_deel_public__g2n_report') }} as g2n_report
            on g2ni.g2n_report_id = g2n_report.g2n_report_id
        left join {{ ref('int_payroll_events') }} as pe
            on g2n_report.payroll_event_external_id = pe.payroll_event_id
        left join worker_and_contributions as wtc
            on g2ni.g2n_report_item_id = wtc.g2n_report_item_id
        left join thirteenth
            on g2ni.g2n_report_item_id = thirteenth.g2n_report_item_id
        left join bonuses
            on g2ni.g2n_report_item_id = bonuses.g2n_report_item_id
        left join vacation_payouts
            on g2ni.g2n_report_item_id = vacation_payouts.g2n_report_item_id
        left join g2n_subcategory_pay_rate
            on g2ni.g2n_report_item_id = g2n_subcategory_pay_rate.g2n_report_item_id
        left join other_wage_additions
            on g2ni.g2n_report_item_id = other_wage_additions.g2n_report_item_id
        left join g2n_gross_deductions
            on g2ni.g2n_report_item_id = g2n_gross_deductions.g2n_report_item_id
        left join g2n_severance
            on g2ni.g2n_report_item_id = g2n_severance.g2n_report_item_id
        left join other_pay_rate_components
            on g2ni.g2n_report_item_id = other_pay_rate_components.g2n_report_item_id
    where g2n_report.g2n_deleted_at is null
)

select *
from final
