select
    o.organization_id,
    o.name as organization_name,
    o.csm,
    o.account_csm_segment,
    o.billing_country_code,
    c.name as billing_country_name,
    o.account_id,
    o.count_shielded_contracts_active
from 
    analytics.dbt_postgres_rds.dim_organization as o
    left join analytics.dbt.dim_country as c
        on o.billing_country_code = c.alpha_2
where
    o.count_shielded_contracts_active > 0
    and (o.csm is null or o.account_csm_segment is null)
    and coalesce(o.is_churn, false) = false
    and o.organization_id not in (3536, 39588, 72564) --exclude Deel HQ, Test and Deel Suppliers;