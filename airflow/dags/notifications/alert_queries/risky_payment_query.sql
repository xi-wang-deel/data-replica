select -- noqa: ST06
    'high_salary_contract' as type, -- noqa: RF04
    contract_id,
    contract_oid,
    contract_type,
    contract_status,
    organization_name,
    employment_country,
    to_char(annual_rate_usd, 'FM$999,999,999') as "AMOUNT",
    admin_dash_link,
    to_varchar(created_at, 'YYYY-MM-DD HH24:MI:SS')
        as "CREATED AT" -- noqa: RF05
from analytics.rpt_payments.rpt_high_salary_contracts
where inserted_at::date = current_date
order by 1, 2
