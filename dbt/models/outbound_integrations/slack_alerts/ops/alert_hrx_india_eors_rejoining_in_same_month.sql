-- alert_hrx_india_eors_rejoining_in_same_month.sql


{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts']
) }}

with base as (
    select
        eor_contracts_base.company_name as organization_name,
        client.email as client_email,
        eor_contracts_base.contract_oid as new_contract_oid,
        to_date(eor_contracts_base.actual_start_date_dd_mm_yyyy, 'DD-MM-YYYY') as new_contract_actual_start_date,
        case
            when eor_contracts_base.organization_id = '3536' then sha2(eor_contracts_base.worker_email, 224)
            else eor_contracts_base.worker_email
        end
            as employee_email,
        case
            when eor_contracts_base.organization_id = '3536' then sha2(eor_contracts_base.worker_name, 224)
            else eor_contracts_base.worker_name
        end as employee_legal_name,
        lag(new_contract_actual_start_date)
            over (partition by eor_contracts_base.worker_email order by new_contract_actual_start_date)
            as previous_contract_end_date,
        lag(eor_contracts_base.contract_oid)
            over (partition by eor_contracts_base.worker_email order by new_contract_actual_start_date)
            as previous_contract_oid

    from
        {{ ref('dim_eor_contracts') }}
            as eor_contracts_base
        left join
            {{ ref('dim_contracts') }}
                as contract
            on eor_contracts_base.contract_id = (contract.contract_id)
        left join
            {{ ref('dim_profile') }}
                as client
            on (client.profile_id) = (contract.client_profile_id)
    where (eor_contracts_base.worker_country_full_name) = 'India'
    order by organization_name
)

select *
from
    base
where
    previous_contract_end_date is not null
    and date_trunc('month', previous_contract_end_date) = date_trunc('month', new_contract_actual_start_date)
    and date_trunc('month', new_contract_actual_start_date) >= date_trunc('month', current_timestamp())

order by previous_contract_end_date desc
