with orgs_w_ic_or_employee_in_us as (
select
    distinct c.organization_id
from analytics.dbt_postgres_rds.dim_profile p
left join analytics.dbt_postgres_rds.fact_contracts c
    on p.profile_id = c.contractor_profile_id
left join analytics.dbt_postgres_rds.dim_organization o
    on c.organization_id = o.organization_id
where p.profile_type in ('contractor', 'direct_employee', 'hris_direct_employee')
    and p.country = 'US'
    and o.account_type = 'Customer'
),

org_w_outsideUS_eor as (
select
    distinct o.organization_id
from analytics.dbt_postgres_rds.dim_organization o
left join analytics.dbt_postgres_rds.fact_contracts c
    on o.organization_id = c.organization_id
left join analytics.dbt_eor.fact_eor_contracts ec
    on c.contract_id = ec.contract_id
where ec.contract_id is not null
    and ec.employment_country != 'US'
    and o.account_type = 'Customer'
),

org_from_survey as (
select
    distinct organization_id
from analytics.dbt_product.fact_integration_survey_answers s
left join analytics.dbt_product.dim_integration_survey_answer_items si
    on s.answer_id = si.answer_id
where si.selected_option_value in ('GUSTO', 'JUSTWORKS')
),

unified_org_ids as (
select * from orgs_w_ic_or_employee_in_us
union
select * from org_w_outsideus_eor
union
select * from org_from_survey
)

select distinct
    p.email,
    coalesce(p.last_organization_id, o.organization_id) as organization_id,
    o.account_id
from analytics.dbt_postgres_rds.dim_profile p
left join analytics.dbt_marketing.unsubscribe_list u
    on p.email = u.email
left join analytics.dbt_postgres_rds.dim_organization o
    on o.poc_profile_id = p.profile_id
where p.last_organization_id in (select organization_id from unified_org_ids)
    and p.profile_type = 'client'
    and u.email is null
    --and o.poc_profile_id is not null
