with base as (
select
    eor_contracts_base.organization_name  as organization_name,
    client."EMAIL"  as client_email,
    eor_contracts_base.contract_oid  as new_contract_oid,
    (eor_contracts_base.actual_start_date::date ) as new_contract_actual_start_date,
    case
         when eor_contracts_base.organization_id = '3536' then sha2(eor_contracts_base.employee_email, 224)
        else eor_contracts_base.employee_email
      end
      as employee_email,
     case
        when eor_contracts_base.organization_id = '3536' then sha2(eor_contracts_base.employee_legal_name, 224)
        else eor_contracts_base.employee_legal_name
      end  as employee_legal_name,
    lag(eor_contracts_base.expected_end_date::date ) over (partition by employee_email order by eor_contracts_base.actual_start_date) as previous_contract_end_date,
    lag(eor_contracts_base.contract_oid  ) over (partition by employee_email order by eor_contracts_base.actual_start_date) as previous_contract_oid

from  analytics.dbt_eor.dim_eor_contracts
     as eor_contracts_base
left join  analytics.dbt_contracts.dim_contracts
     as contract on eor_contracts_base.contract_id = (contract."CONTRACT_ID")
left join  analytics.dbt_postgres_rds.dim_profile
     as client on (client."PROFILE_ID") = (contract."CLIENT_PROFILE_ID")
where (eor_contracts_base.employment_country_name ) = 'India'
order by 1
)

select *
from
base
where
previous_contract_end_date is not null
and date_trunc('month', previous_contract_end_date) = date_trunc('month', new_contract_actual_start_date)
and   date_trunc('month', new_contract_actual_start_date) >= date_trunc('month', current_timestamp())

order by previous_contract_end_date desc