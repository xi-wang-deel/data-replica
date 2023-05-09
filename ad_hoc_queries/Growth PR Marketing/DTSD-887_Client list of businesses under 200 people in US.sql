with us_based_orgs as (
    select distinct organization_id
    from analytics.dbt_postgres_rds.dim_organization
    where (legal_entity_country_code = 'US' or billing_country_code = 'US')
        and account_type = 'Customer'
        and company_size_segment in ('1. Lower SMB: 1-50','2. Upper SMB: 51-200')
),

orgs_of_us_based_employee as (
    select distinct c.organization_id
    from analytics.dbt_postgres_rds.dim_profile p
    left join analytics.dbt_postgres_rds.fact_contracts c
        on p.profile_id = c.contractor_profile_id
    left join analytics.dbt_postgres_rds.dim_organization o
        on c.organization_id = o.organization_id
    where p.profile_type = 'contractor'
        and p.country = 'US'
        and o.account_type = 'Customer'
        and o.company_size_segment in ('1. Lower SMB: 1-50','2. Upper SMB: 51-200')
),

unified_orgs as (
    select
        *
    from us_based_orgs
    union
    select
        *
    from orgs_of_us_based_employee
),

orgs_with_us_eor as (
    select distinct o.organization_id
    from analytics.dbt_postgres_rds.dim_organization o
    left join analytics.dbt_postgres_rds.fact_contracts c
        on o.organization_id = c.organization_id
    left join analytics.dbt_eor.fact_eor_contracts ec
        on c.contract_id = ec.contract_id
    where ec.contract_id is not null
)

select
    distinct p.email, o.organization_id, o.account_id
from analytics.dbt_postgres_rds.dim_profile p
left join analytics.dbt_marketing.unsubscribe_list u
    on p.email = u.email
left join analytics.dbt_postgres_rds.dim_organization o
    on o.poc_profile_id = p.profile_id
where p.last_organization_id in (select organization_id from unified_orgs)
    and p.last_organization_id not in (select organization_id from orgs_with_us_eor)
    and p.profile_type = 'client'
    and u.email is null
    and o.poc_profile_id is not null