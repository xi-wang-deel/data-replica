-- rpt_mobility_customer_h1b_activity.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'employer',
    tags = ['daily', 'mobility']
  )
}}


with h1b_companies as (
    select
        employer,
        lower(employer) as employer_lc,
        sum(initial_approval) + sum(continuing_approval) as total_h1b_approvals,
        max(fiscal_year) as last_request_year
    from {{ ref('stg_deel_mobility__h1b_visa_customers') }}
    group by 1, 2
),

prospects as (
    select
        prospect_id,
        opportunity_id,
        lower(prospect_company) as company_name
    from {{ ref('salesforce_prospects') }}
    qualify row_number() over (partition by company_name order by prospect_created_at desc) = 1
),

actual_orgs as (
    select
        lower(legal_company_name_clean) as company_name,
        organization_id,
        organization_uuid
    from {{ ref('dim_organization') }}
    where
        total_contracts_ever > 0
        and
        not is_fake_org
    qualify row_number() over (partition by lower(legal_company_name_clean) order by created_date desc) = 1
),

mob_cases as (
    select distinct organization_id
    from {{ ref('fact_mobility_cases') }}
),

final as (
    select
        hc.employer,
        hc.total_h1b_approvals,
        hc.last_request_year,
        pr.prospect_id,
        pr.opportunity_id,
        mc.organization_id is not null as has_mobility_case,
        do.organization_id
    from
        h1b_companies as hc
        left join actual_orgs as do
            on hc.employer_lc = do.company_name
        left join prospects as pr
            on hc.employer_lc = pr.company_name
        left join mob_cases as mc
            on do.organization_uuid = mc.organization_id
)

select *
from final
