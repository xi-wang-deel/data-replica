select
    o.name as organization_name,
    c.admin_dash_link,             
    c.status as contract_status,
    TO_CHAR(ec.salary_usd, 'FM$999,999,999') as yearly_rate_usd
from analytics.dbt_eor.fact_eor_contracts ec
inner join analytics.dbt_contracts.dim_contracts c 
    on ec.contract_id = c.contract_id
left join analytics.dbt_postgres_rds.dim_organization o 
    on c.organization_id = o.organization_id
where 
    ec.salary_usd > '300000'
    and c.created_at >= timeadd(hour, -2, current_timestamp());