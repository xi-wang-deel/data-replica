-- rpt_organizations_cleaning_missing_salesforce_link.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core',
    unique_key = 'organization_id',
    tags = ['weekly', 'core']
  )
}}
with orgs_w_revenue as (
    select organization_id
    from {{ ref('fact_revenues') }}
    where
        date_trunc(month, revenue_date) between
        date_trunc(month, current_date) - interval '1 months'
        and date_trunc(month, current_date)
    group by 1
    having sum(revenue_in_usd) > 0
),

orgs_w_contracts as (
    select
        organization_id as organization_id,
        count(*) as nb_contracts
    from {{ ref('dim_contracts') }}
    where status = 'in_progress'
    group by 1
),

merged as (
    select coalesce(orgs_w_contracts.organization_id, orgs_w_revenue.organization_id) as organization_id
    from orgs_w_revenue
        full outer join orgs_w_contracts
            on orgs_w_revenue.organization_id = orgs_w_contracts.organization_id
),


orgs_last_month_revenue as (
    select
        organization_id,
        date_trunc(month, revenue_date)::date as rev_month,
        round(sum(revenue_in_usd)) as revenue_usd
    from {{ ref('fact_revenues') }}
    where organization_id is not null
    group by 1, 2
    -- we want the CTE to be at the organization grain, with the last month revenue
    qualify row_number() over (partition by organization_id order by rev_month desc) = 1
),


orgs_admin_emails as (
    select
        merged.organization_id,
        strtok_to_array(o.organization_admin_emails, ',') as organization_admin_emails
    from merged
        inner join {{ ref('dim_organization') }} as o on merged.organization_id = o.organization_id
    where
        o.account_id is null
        and not regexp_like(o.name, '.*test.*|.*serjio.*|.*deel.*', 'i')

),

organizations_w_admin_email_domain as (
    select
        o.organization_id,
        split(trim(admin_email.value), '@')[1]::varchar as admin_email_domain
    from orgs_admin_emails as o,
        lateral flatten(input => o.organization_admin_emails) as admin_email
),

organizations_w_most_frequent_admin_email_domain as (
    select
        organization_id,
        mode(admin_email_domain) as most_frequent_admin_email_domain,
        count(distinct admin_email_domain) as nb_distinct_admin_email_domain
    from organizations_w_admin_email_domain
    group by 1
),

organizations as (
    select
        orgs.organization_id,
        concat('https://admin.deel.network/organizations/', orgs.organization_id, '/overview') as admin_url,
        o.name as organization_name,
        orgs.most_frequent_admin_email_domain,
        o.created_date as organization_creation_date,
        oc.nb_contracts as nb_active_contracts,
        olmr.revenue_usd as last_month_revenue_usd
    from organizations_w_most_frequent_admin_email_domain as orgs
        left join {{ ref('dim_organization') }} as o on orgs.organization_id = o.organization_id
        left join orgs_w_contracts as oc on orgs.organization_id = oc.organization_id
        left join orgs_last_month_revenue as olmr on orgs.organization_id = olmr.organization_id

),

all_sf_email_domains as (
    select
        email_domain,
        count(*) as nb_accounts_on_email_domain,
        mode(account_owner) as most_frequent_account_owner,
        array_agg(iff(not is_account_already_mapped_to_orga, account_id, null)) as account_ids_not_mapped_to_orga,
        array_agg(iff(not is_account_already_mapped_to_orga, account_infos, null)) as account_infos_not_mapped_to_orga
    from {{ ref('rpt_organizations_cleaning_sf_accounts_email_domains') }}
    group by 1
),

unique_sf_email_domains as (
    select *
    from {{ ref('rpt_organizations_cleaning_sf_accounts_email_domains') }}
    where is_unique_email_domain
),

final as (
    select
        o.organization_id,
        o.admin_url,
        o.organization_name,
        o.most_frequent_admin_email_domain,
        o.organization_creation_date,
        o.nb_active_contracts,
        o.last_month_revenue_usd,
        case
            when aed.email_domain is null then 'no match'
            when aed.nb_accounts_on_email_domain > 10 then '10+ matches in salesforce'
            when ued.is_account_already_mapped_to_orga then 'one match, account already mapped'
            when not ued.is_account_already_mapped_to_orga then 'one match, account not mapped'
            when array_size(aed.account_ids_not_mapped_to_orga) = 1 then 'one match, account not mapped'
            when array_size(aed.account_ids_not_mapped_to_orga) > 1 then 'multiple matches'
            when array_size(aed.account_ids_not_mapped_to_orga) = 0 then 'no match'
        end as status,

        iff(
            status = 'one match, account not mapped', coalesce(ued.account_id, aed.account_ids_not_mapped_to_orga[0]),
            null
        ) as matched_unmapped_account_id,
        iff(status = 'one match, account already mapped', ued.account_id, null) as matched_already_mapped_account_id,
        ued.mapped_organization_id,
        iff(ued.mapped_organization_id is not null, coalesce(rev_mapped_org.revenue_usd, 0), null) as mapped_org_revenue_last_month,
        iff(status = 'multiple matches', aed.account_infos_not_mapped_to_orga, null) as potential_matches,
        iff(status = 'multiple matches', aed.most_frequent_account_owner, null) as most_frequent_account_owner

    from organizations as o
        left join all_sf_email_domains as aed on o.most_frequent_admin_email_domain = aed.email_domain
        left join unique_sf_email_domains as ued on o.most_frequent_admin_email_domain = ued.email_domain
        left join orgs_last_month_revenue as rev_mapped_org on ued.mapped_organization_id = rev_mapped_org.organization_id
)

select
    organization_id,
    admin_url,
    organization_name,
    most_frequent_admin_email_domain,
    organization_creation_date,
    nb_active_contracts,
    last_month_revenue_usd,
    status,
    concat('https://deel.lightning.force.com/', matched_unmapped_account_id) as matched_unmapped_account_id,
    concat('https://deel.lightning.force.com/', matched_already_mapped_account_id) as matched_already_mapped_account_id,
    mapped_organization_id,
    mapped_org_revenue_last_month,
    most_frequent_account_owner,
    potential_matches
from final
