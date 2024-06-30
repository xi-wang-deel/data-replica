-- int_g2n_report_items_flattened.sql

{{
  config(
    materialized = 'incremental',
    unique_key = 'g2n_report_item_id',
    schema = 'payroll',
    tags = ['hourly'],
    on_schema_change = 'sync_all_columns'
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
        'EE - Income Tax', 'Total Taxes', 'Gross Deduction'
    ]
-%}

-- total hours = hours paid | need to me renamed
/* add below the string fields to be extracted from json field 'data' */
{%- set data_string_fields =
    [
        'Contract id', 'Employee Name'
    ]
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
    {% set new_field = field.lower().replace(' ', '_').replace('-', '_') %}
    {% do numerical_column_names.append(new_field) %}
{% endfor %}

/* get the values in 'string_fields' and create the field names to show in final cte.
    The 'contract_id' is actually the 'contract_oid' field
 */
{% set string_column_names = [] %}
{% for field in data_string_fields %}
    {% set new_field = field.lower().replace(' ', '_').replace('-', '_') %}
    {% if new_field == 'contract_id' %}
        {% set new_field = 'contract_oid' %}
    {% endif %}
    {% do string_column_names.append(new_field) %}
{% endfor %}

/* Pulling data from staging model */
with g2n_items_source as (
    select * from {{ ref('stg_deel_public__g2n_report_items') }}
    {% if is_incremental() %}
        where updated_at >= (select max(updated_at) from {{ this }})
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
            {% set new_field = field.lower().replace(' ', '_').replace('-', '_') %}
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
            {% if not loop.last %},{% endif %}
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
            {% if not loop.last %},{% endif %}
        {% endfor %}
    from numerical_fields_transformed
),

/* cast the cleaned numerical fields to be numerical format */
casted_numerical_fields as (
    select
        g2n_report_item_id,
        {% for field in numerical_column_names %}
            try_cast({{ field }} as number(22, 2)) as {{ field }}
            {% if not loop.last %},{% endif %}
        {% endfor %}
    from numerical_fields_transformed_no_commas
),

/* transforming all null values to be 0. It is important for calculated fields in final CTE */
null_as_zero_numerical_fields as (
    select
        g2n_report_item_id,
        {% for field in numerical_column_names %}
            coalesce({{ field }}, 0) as {{ field }}
            {% if not loop.last %},{% endif %}
        {% endfor %}
    from casted_numerical_fields
),

/* -----
End of CTEs to clean and standardize numerical fields from json 'data' field
-----  */

/* Casting string fields to be string format and and renaming according to set rules */
string_fields_transformed as (
    select
        g2n_report_item_id,
        {% for field in data_string_fields %}
            data['{{ field }}']::string as {{ string_column_names[loop.index0] }}
            {% if not loop.last %},{% endif %}
        {% endfor %}
    from g2n_items_source
),

all_transformed_fields as (
    select
        g2ni.g2n_report_item_id,

        -- string transformed fields
        {% for field in string_column_names %}
            string.{{ field }}
            {% if not loop.last %},{% endif %}
        {% endfor %},

        -- numerical transformed fields
        {% for field in numerical_column_names %}
            numerical.{{ field }}
            {% if not loop.last %},{% endif %}
        {% endfor %}

    from g2n_items_source as g2ni
        left join null_as_zero_numerical_fields as numerical
            on g2ni.g2n_report_item_id = numerical.g2n_report_item_id
        left join string_fields_transformed as string
            on g2ni.g2n_report_item_id = string.g2n_report_item_id
),

coalescing_transformed_fields as (
    select
        g2n_report_item_id,
        contract_oid,
        employee_name,
        coalesce(base_salary, eor_ops_current_pay_cycle_base_salary) as base_salary,
        gross_pay,
        coalesce(net_pay, net_salary, eor_ops_net_salary) as net_pay,
        coalesce(employer_contribution, eor_ops_employer_contributions) as employer_contribution,
        case
            when coalesce(ee___income_tax, total_taxes) < 0 then coalesce(ee___income_tax, total_taxes) * (-1)
            else coalesce(ee___income_tax, total_taxes)
        end as employee_income_tax,
        gross_deduction,
        employer_cost,
        funding_amount,
        eor_ops_severance_payout,
        total_severance_pay,
        eor_ops_vacation_accrual_payout,
        not_paid_through_deel,
        paid_through_deel
    from all_transformed_fields
),

final as (
    select
        -- IDs
        g2ni.g2n_report_item_id,
        g2ni.g2n_report_id,
        g2ni.contract_id,

        -- Strings
        ctf.contract_oid,
        ctf.employee_name,

        -- Numerics
        ctf.base_salary,
        ctf.gross_pay,
        ctf.net_pay,
        ctf.employer_contribution,
        ctf.employee_income_tax,
        ctf.gross_pay - ctf.base_salary - ctf.gross_deduction as employee_bonuses_and_allowances,
        ctf.gross_pay - ctf.net_pay as employee_deductions_and_taxes,

        case
            when pe.experience_type = 'EOR' then ctf.employer_contribution + ctf.gross_pay
            else ctf.employer_cost
        end as employer_total_liabilities,

        ctf.funding_amount,
        ctf.eor_ops_severance_payout,
        ctf.total_severance_pay,
        ctf.eor_ops_vacation_accrual_payout,
        ctf.not_paid_through_deel,
        ctf.paid_through_deel,

        -- Booleans

        -- Dates

        -- Timestamps
        g2ni.created_at,
        g2ni.updated_at,
        g2ni.deleted_at

    from g2n_items_source as g2ni
        left join coalescing_transformed_fields as ctf
            on g2ni.g2n_report_item_id = ctf.g2n_report_item_id
        left join {{ ref('stg_deel_public__g2n_report') }} as g2n_report
            on g2ni.g2n_report_id = g2n_report.g2n_report_id
        left join {{ ref('int_payroll_events') }} as pe
            on g2n_report.payroll_event_external_id = pe.payroll_event_id
    where g2n_report.g2n_deleted_at is null
)

select *
from final
