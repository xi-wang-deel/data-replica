{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ["hourly", "eor"]
) }}

select
    eor_sow_id,
    eor_contract_id,
    employee_template_id,
    client_template_id,
    employee_personal_id,
    start_date,
    late_start_date,
    created_at,
    updated_at,
    sent_to_client_at,
    sent_to_employee_at,
    eor_client_signed_at,
    eor_employee_signed_at,
    client_signed_at,
    employee_signed_at,
    trim(job_title) as job_title,
    employee_legal_name,
    employee_email,
    employee_address,
    employee_nationality,
    employment_type,
    effective_date,
    employer_cost,
    management_fee,
    health_benefit,
    variable,
    annual_variable_compensation,
    organization_type,
    holidays,
    holidays_type,
    probation_period_type,
    probation_period,
    scope,
    end_date,
    management_fee_usd,
    amended_items,
    salary,
    initial as is_initial,
    status,
    employee_qualification,
    eor_client_signature,
    eor_employee_signature,
    employee_signature,
    client_signature,
    row_number() over(partition by eor_contract_id order by created_at asc) as amendments_order,
    case
        when datediff('day',created_at,current_date()) > 30 then ' 30 days +'
        else to_char(created_at,'yyyy-mm-dd')
    end as created_date_category
from
    {{ active_snapshot('eor_sow_snapshot') }}
