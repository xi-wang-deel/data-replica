-- eor_joiners_and_leavers_nl.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = "eor",
    tags = ['hourly', 'eor']
) }}

with eor_contracts as (

    select *
    from {{ ref('int_eor_contracts') }}

),

eor_sow as (

    select *
    from {{ ref('stg_deel_public_eor__eor_sow') }}

),

personal_information as (

    select *
    from {{ ref('int_contract_personal_information') }}

),

additional_info as (

    select *
    from {{ ref('int_employee_contract_additional_info') }}

),

joiners as (
    select
        'joiner' as joiner_or_leaver,
        eor.contract_oid,
        eor.worker_name,
        eor.worker_first_name,
        eor.worker_last_name,
        eor.start_date,
        pii.dob as date_of_birth,
        pii.employee_address,
        es.work_hours_per_week,
        eor.job_title,
        eor.end_date,
        cai.bsn,
        eor.description
    from eor_contracts as eor
        left join eor_sow as es
            on
                eor.eor_contract_id = es.eor_contract_id
                and es.status = 'active'
        left join personal_information as pii
            on eor.contract_id = pii.contract_id
        left join additional_info as cai
            on eor.eor_employee_contract_id = cai.employee_contract_id
    where
        eor.start_date >= current_date() - interval '30 days' and eor.start_date < current_date()
        and eor.employment_country = 'NL'
        and eor.status = 'in_progress'
        and eor.is_internal = false
        and eor.is_probable_fake_quote = false
        and eor.is_duplicate = false
        and eor.eor_type = 'deel'
),

leavers as (
    select
        'leaver' as joiner_or_leaver,
        eor.contract_oid,
        eor.worker_name,
        eor.worker_first_name,
        eor.worker_last_name,
        eor.start_date,
        pii.dob as date_of_birth,
        pii.employee_address,
        es.work_hours_per_week,
        eor.job_title,
        eor.end_date,
        cai.bsn,
        eor.description
    from eor_contracts as eor
        left join eor_sow as es
            on
                eor.eor_contract_id = es.eor_contract_id
                and es.status = 'active'
        left join personal_information as pii
            on eor.contract_id = pii.contract_id
        left join additional_info as cai
            on eor.eor_employee_contract_id = cai.employee_contract_id
    where
        eor.end_date >= current_date() - interval '30 days' and eor.end_date < current_date()
        and eor.employment_country = 'NL'
        and eor.is_internal = false
        and eor.is_probable_fake_quote = false
        and eor.is_duplicate = false
        and eor.eor_type = 'deel'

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
