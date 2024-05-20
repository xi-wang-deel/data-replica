{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ["hourly", "eor"]
) }}

with eor_sow_history as (
    select
        eor_contract_id,
        dbt_valid_from as updated_at,
        employee_legal_name,
        employee_email,
        employee_nationality,
        employee_address,
        employee_personal_id,
        lag(employee_legal_name) over (partition by eor_contract_id order by dbt_valid_from) as previous_employee_legal_name,
        lag(employee_email) over (partition by eor_contract_id order by dbt_valid_from) as previous_employee_email,
        lag(employee_nationality) over (partition by eor_contract_id order by dbt_valid_from) as previous_employee_nationality,
        lag(employee_address) over (partition by eor_contract_id order by dbt_valid_from) as previous_employee_address,
        lag(employee_personal_id) over (partition by eor_contract_id order by dbt_valid_from) as previous_employee_personal_id
    from {{ ref('eor_sow_snapshot') }}
    where status = 'active'
)

select
    {{ dbt_utils.generate_surrogate_key(['eor_contract_id', 'updated_at']) }} as unique_key,
    eor_contract_id,
    updated_at,
    case when previous_employee_legal_name != employee_legal_name then object_construct(previous_employee_legal_name, employee_legal_name) end as employee_legal_name_changed,
    case when previous_employee_email != employee_email then object_construct(previous_employee_email, employee_email) end as employee_email_changed,
    case when previous_employee_nationality != employee_nationality then object_construct(previous_employee_nationality, employee_nationality) end as employee_nationality_changed,
    case 
        when previous_employee_address != employee_address
            and previous_employee_address is not null 
            and previous_employee_address not in ('Employee address', '., ., .')
            and employee_address not in ('Employee address', '., ., .')
            then object_construct(previous_employee_address, employee_address) 
    end as employee_address_changed,
    case 
        when previous_employee_personal_id != employee_personal_id
            and previous_employee_personal_id is not null
            and previous_employee_personal_id != '.'
            and employee_personal_id != '.'
            then object_construct(previous_employee_personal_id, employee_personal_id) 
    end as employee_personal_id_changed
from eor_sow_history
where 
    (previous_employee_legal_name != employee_legal_name
        and previous_employee_legal_name is not null)
    or (previous_employee_email != employee_email
        and previous_employee_email is not null)
    or (previous_employee_nationality != employee_nationality
        and previous_employee_nationality is not null)
    or (previous_employee_address != employee_address
         and previous_employee_address is not null 
         and previous_employee_address not in ('Employee address', '., ., .')
         and employee_address not in ('Employee address', '., ., .'))
    or (previous_employee_personal_id != employee_personal_id
        and previous_employee_personal_id is not null
        and previous_employee_personal_id != '.'
        and employee_personal_id != '.')
