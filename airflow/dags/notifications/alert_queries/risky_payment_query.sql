select
    'high_salary_contract' as TYPE,
    contract_id,
    contract_oid,
    CONTRACT_TYPE,
    contract_status,
    ORGANIZATION_NAME,
    employment_country,
    TO_CHAR(annual_Rate_usd, 'FM$999,999,999') as "AMOUNT",
    admin_dash_link,
    to_varchar(created_at, 'YYYY-MM-DD HH24:MI:SS') as "CREATED AT"
from analytics.dbt_payments.rpt_high_salary_contracts
where inserted_at::date = current_date
order by 1,2
