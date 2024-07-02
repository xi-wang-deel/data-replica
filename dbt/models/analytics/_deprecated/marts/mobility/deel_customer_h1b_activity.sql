-- deel_customer_h1b_activity.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = '',
    tags = ['legalpad'],
    enabled = False
  )
}}

with h1b_companies as (
    select
        h1b.employer,
        lower(h1b.employer) as employer_lc,
        sum(h1b.initial_approvals) + sum(h1b.continuing_approvals) as total_h1b_approvals
    from
        {{ ref("int_google_sheets_h1b_companies_by_year") }} as h1b
    group by h1b.employer, employer_lc
),

-- company poc block is commented out because unreliable
/*
company_pocs as (
    select distinct
        o.organization_id,
        p.profile_id,
        p.email,
        op.department,
        iff(opp.main_poc_c is not null, 1, 0) as is_poc
    from
        {{ ref("dim_organization") }} as o
        left join analytics.dbt_postgres_rds.dim_profile p
            on o.organization_id = p.last_organization_id
            and p.profile_type = 'client'
        left join {{ ref("dim_organization_profiles") }} as op
            on o.organization_id = op.organization_id
            and op.department is not null
        left join raw.salesforce.contact as c
            on c.email = p.email
        left join raw.salesforce.opportunity as opp
            on c.id = opp.main_poc_c
            and opp.main_poc_c is not null
),

 */

dim_orgs as (
    select
        do.organization_id,
        do.legal_company_name_clean,
        lower(do.legal_company_name_clean) as lcnc,
        hc.employer_lc,
        do.account_id,
        do.account_name,
        do.website,
        do.company_size_segment,
        do.company_segment,
        do.csm_id,
        do.csm,
        do.csm_email,
        do.cs_customer_tier,
        hc.total_h1b_approvals
    from
        {{ ref("dim_organization") }} as do
        left join h1b_companies as hc
            on hc.employer_lc = lcnc
    where do.is_fake_org = false
),

contract_join_and_filter as (
    select
        dim_orgs.organization_id,
        dim_orgs.legal_company_name_clean,
        dim_orgs.account_id,
        dim_orgs.account_name,
        dim_orgs.website,
        dim_orgs.company_size_segment,
        dim_orgs.company_segment,
        dim_orgs.csm_id,
        dim_orgs.csm,
        dim_orgs.csm_email,
        dim_orgs.cs_customer_tier,
        dim_orgs.total_h1b_approvals
    from
        dim_orgs
        left join {{ ref("fact_organization_activity") }} as foa
            on foa.organization_id = dim_orgs.organization_id
    where
        foa.date = '2022-11-01'
        and foa.total_contracts_payable > 0
        and dim_orgs.employer_lc is not null
        and dim_orgs.account_id is not null
)

select *
from contract_join_and_filter
