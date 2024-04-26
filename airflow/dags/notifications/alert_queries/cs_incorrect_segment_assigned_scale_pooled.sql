select
    organization_id,
    name as organization_name,
    csm,
    account_csm_segment,
    billing_country_code,
    account_id,
    count_eor_contracts_active,
    total_arr_saas
from analytics.dbt_postgres_rds.dim_organization
where
    (total_arr_saas > 20000 or count_eor_contracts_active > 0)
    and csm in ('Scaled Pooled', 'CSM Team')
    and coalesce(is_churn, false) = false
