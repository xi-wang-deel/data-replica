with base as (
select
    eor_contracts_base.company_name  as organization_name,
    client."EMAIL"  as client_email,
    eor_contracts_base.contract_oid  as new_contract_oid,
    TO_DATE(eor_contracts_base.ACTUAL_START_DATE_DD_MM_YYYY, 'DD-MM-YYYY') as new_contract_actual_start_date,
    case
         when eor_contracts_base.organization_id = '3536' then sha2(eor_contracts_base.worker_email, 224)
        else eor_contracts_base.worker_email
      end
      as employee_email,
     case
        when eor_contracts_base.organization_id = '3536' then sha2(eor_contracts_base.worker_name, 224)
        else eor_contracts_base.worker_name
      end  as employee_legal_name,
    lag(new_contract_actual_start_date) over (partition by eor_contracts_base.worker_email order by new_contract_actual_start_date) as previous_contract_end_date,
    lag(eor_contracts_base.contract_oid  ) over (partition by eor_contracts_base.worker_email order by new_contract_actual_start_date) as previous_contract_oid

from  ANALYTICS.EOR.DIM_EOR_CONTRACTS
     as eor_contracts_base
left join  analytics.core.dim_contracts
     as contract on eor_contracts_base.contract_id = (contract."CONTRACT_ID")
left join  analytics.core.dim_profile
     as client on (client."PROFILE_ID") = (contract."CLIENT_PROFILE_ID")
where (eor_contracts_base.worker_country_full_name ) = 'India'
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
