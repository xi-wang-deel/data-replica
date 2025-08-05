-- eor_joiners_and_leavers_nl.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = "eor",
    tags = ['hourly', 'eor']
) }}

with initials as (

    select
        eor.contract_oid,
        eor.worker_name,
        array_to_string(
            array_agg(distinct left(trim(word.value), 1)),
            ''
        ) as initials
    from {{ ref('int_eor_contracts') }} as eor,
        table(
            split_to_table(eor.worker_name, ' ')
        ) as word
    group by eor.worker_name, eor.contract_oid

),

eor_contracts as (

    select *
    from {{ ref('int_eor_contracts') }}

),

personal_information as (

    select *
    from {{ ref('stg_sensitive_internal__contract_personal_information') }}

),

additional_info as (

    select *
    from {{ ref('int_employee_contract_additional_info') }}

),

addresses as (

    select
        eor.eor_contract_id,
        p.company_data:street::string as street,
        p.company_data:city::string as city,
        p.company_data:country::string as country,
        p.company_data:zip::string as zip,
        array_to_string([street, city, country], ', ') as address
    from eor_contracts as eor
        left join {{ ref('stg_deel_public__profile') }} as p
            on eor.worker_profile_id = p.profile_id

),

joiners as (
    select
        eor.payroll_legal_entity_id as "Code_Employer",
        iff(cai.bsn rlike '^[0-9]+$', cai.bsn, '') as social_security_number,
        eor.contract_oid as "Personnel_Number",
        eor.contract_oid as "EmployeeID",
        eor.worker_last_name as "Birth_surname",
        '' as "Surname_prefix",
        '' as "Partner_surname",
        '' as "Partner_prefix",
        1 as "Name_notation_preference",
        i.initials as "Initials",
        eor.worker_first_name as "First_name",
        case
            when lower(pii.gender) = 'male' then 'M'
            when lower(pii.gender) = 'female' then 'F'
            else 'O'
        end as "Gender",
        to_char(pii.dob, 'DD-MM-YYYY') as "Birth_date",
        '' as "Date_of_death",
        array_to_string(regexp_substr_all(a.address, '[A-Za-z]+( [A-Za-z]+)?( [A-Za-z]+)?'), ', ') as "address",
        array_to_string(regexp_substr_all(a.address, '\\b\\w*\\d+\\w*\\b'), ', ') as "house_number",
        '' as "House_number_suffix",
        a.zip as "Postal_code",
        a.city as "City",
        coalesce(a.country, right("address", 2)) as "Land_Code",
        '' as "Phone_work",
        '' as "Phone_private",
        '' as "Phone_mobile",
        '' as "Email_address_work",
        '' as "Email_address_private",
        to_char(eor.start_date, 'DD-MM-YYYY') as "Start_date_of_labor_contract",
        to_char(eor.end_date, 'DD-MM-YYYY') as "End_date_of_labor_contract",
        '' as "SupervisorID",
        eor.contract_oid as "EM_number",
        'General' as "Code_Department",
        'General' as "Name_Department",
        'General' as "Code_Function",
        'General' as "Name_Function",
        '' as "Function_Group",
        eor.work_hours_per_week as "Scope_employment",
        to_char(eor.start_date, 'DD-MM-YYYY') as "Start_date_of_employment",
        to_char(eor.end_date, 'DD-MM-YYYY') as "End_date_of_employment",
        '' as "Gross_wage",
        '' as "Payroll_tax_number",
        '' as "Sector_code",
        '' as "Risk_premium_group",
        '' as "Employment_Category_code_1",
        '' as "Employment_Category_code_2",
        '' as "Employment_Category_code_3",
        '' as "Employment_Category_code_4",
        '' as "Employment_Category_code_5",
        '' as "Employment_type",
        '' as "No_Risk_status"
    from eor_contracts as eor
        left join personal_information as pii
            on eor.contract_id = pii.contract_id
        left join additional_info as cai
            on eor.eor_employee_contract_id = cai.employee_contract_id
        left join initials as i
            on eor.contract_oid = i.contract_oid
        left join addresses as a
            on eor.eor_contract_id = a.eor_contract_id
    where
        eor.start_date < current_date()
        and eor.employment_country = 'NL'
        --         and eor.status = 'in_progress'
        and eor.is_internal = false
        and eor.is_probable_fake_quote = false
        and eor.is_duplicate = false
        and eor.eor_type = 'deel'
        and eor.is_fully_countersigned = true
),

leavers as (
    select
        eor.payroll_legal_entity_id as "Code_Employer",
        iff(cai.bsn rlike '^[0-9]+$', cai.bsn, '') as social_security_number,
        eor.contract_oid as "Personnel_Number",
        eor.contract_oid as "EmployeeID",
        eor.worker_last_name as "Birth_surname",
        '' as "Surname_prefix",
        '' as "Partner_surname",
        '' as "Partner_prefix",
        1 as "Name_notation_preference",
        i.initials as "Initials",
        eor.worker_first_name as "First_name",
        case
            when lower(pii.gender) = 'male' then 'M'
            when lower(pii.gender) = 'female' then 'F'
            else 'O'
        end as "Gender",
        to_char(pii.dob, 'DD-MM-YYYY') as "Birth_date",
        '' as "Date_of_death",
        array_to_string(regexp_substr_all(a.address, '[A-Za-z]+( [A-Za-z]+)?( [A-Za-z]+)?'), ', ') as "address",
        array_to_string(regexp_substr_all(a.address, '\\b\\w*\\d+\\w*\\b'), ', ') as "house_number",
        '' as "House_number_suffix",
        a.zip as "Postal_code",
        a.city as "City",
        coalesce(a.country, right("address", 2)) as "Land_Code",
        '' as "Phone_work",
        '' as "Phone_private",
        '' as "Phone_mobile",
        '' as "Email_address_work",
        '' as "Email_address_private",
        to_char(eor.start_date, 'DD-MM-YYYY') as "Start_date_of_labor_contract",
        to_char(eor.end_date, 'DD-MM-YYYY') as "End_date_of_labor_contract",
        '' as "SupervisorID",
        eor.contract_oid as "EM_number",
        'General' as "Code_Department",
        'General' as "Name_Department",
        'General' as "Code_Function",
        'General' as "Name_Function",
        '' as "Function_Group",
        eor.work_hours_per_week as "Scope_employment",
        to_char(eor.start_date, 'DD-MM-YYYY') as "Start_date_of_employment",
        to_char(eor.end_date, 'DD-MM-YYYY') as "End_date_of_employment",
        '' as "Gross_wage",
        '' as "Payroll_tax_number",
        '' as "Sector_code",
        '' as "Risk_premium_group",
        '' as "Employment_Category_code_1",
        '' as "Employment_Category_code_2",
        '' as "Employment_Category_code_3",
        '' as "Employment_Category_code_4",
        '' as "Employment_Category_code_5",
        '' as "Employment_type",
        '' as "No_Risk_status"
    from eor_contracts as eor
        left join personal_information as pii
            on eor.contract_id = pii.contract_id
        left join additional_info as cai
            on eor.eor_employee_contract_id = cai.employee_contract_id
        left join initials as i
            on eor.contract_oid = i.contract_oid
        left join addresses as a
            on eor.eor_contract_id = a.eor_contract_id
    where
        eor.end_date < current_date
        and eor.employment_country = 'NL'
        and eor.is_internal = false
        and eor.is_probable_fake_quote = false
        and eor.is_duplicate = false
        and eor.eor_type = 'deel'
        -- Keep this status filter because Leavers with these statuses were never reported.
        -- And unlike the "in_progress" status for joiners, these should never change once the contract is ended.
        and eor.status not in ('rejected', 'cancelled', 'user_cancelled')
        and eor.is_fully_countersigned = true

),

final as (

    select *
    from joiners
    union all
    select *
    from leavers

)

select *
from final
