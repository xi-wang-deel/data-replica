select
    organization_id,
    name as organization_name,
    csm,
    account_csm_segment,
    billing_country_code,
    account_id,
    count_eor_contracts_active
from analytics.dbt_postgres_rds.dim_organization
where
    count_eor_contracts_active > 0
    and (csm is null or account_csm_segment is null)
    and coalesce(is_churn, false) = false
    and organization_id != 3536 --exclude Deel HQ
