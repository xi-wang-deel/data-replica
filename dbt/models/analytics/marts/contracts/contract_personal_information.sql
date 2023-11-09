--contract_personal_information.sql

{{
  config(
    materialized= 'table',
    unique_key = 'contract_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'contracts',
    tags = ['daily']
  )
}}


with final as (

    select
        contract_id,
        employee_id,
        employee_oid,
        contract_type,
        first_name,
        last_name,
        gender,
        ssn,
        email,
        street,
        city,
        state,
        country,
        zip,
        dob,
        phone_number,
        job_title,
        salary,
        salary_currency,
        employment_start_date,
        employment_end_date,
        bank_information_status,
        bank_information_account_number_type,
        bank_information_account_number,
        bank_information_bank_code_1_type,
        bank_information_bank_code_1,
        bank_information_bank_code_2_type,
        bank_information_bank_code_2,
        bank_information_bank_name

    from {{ ref('int_contract_personal_information' ) }}

)

select *
from final
