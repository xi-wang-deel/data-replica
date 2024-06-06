select
    o.organization_id,
    o.name as organization_name,
    o.csm,
    o.account_csm_segment,
    o.billing_country_code,
    c.name as billing_country_name,
    o.account_id,
    o.count_eor_contracts_active,
    o.total_arr_saas
from 
    analytics.dbt_postgres_rds.dim_organization as o
    left join analytics.dbt.dim_country as c
        on o.billing_country_code = c.alpha_2
where
    (o.total_arr_saas > 20000 or o.count_eor_contracts_active > 0)
    and o.csm in ('Scaled Pooled', 'CSM Team')
    and coalesce(o.is_churn, false) = false
