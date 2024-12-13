-- rpt_organizations_cleaning_missing_salesforce_link.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core',
    unique_key = 'organization_id',
    tags = ['weekly', 'core']
  )
}}

with organizations_missing_sf_account as (
    select
        o.organization_id as organization_id,
        strtok_to_array(o.organization_admin_emails, ',') as organization_admin_emails
    from {{ ref('dim_contracts') }} as c
        inner join {{ ref('dim_organization') }} as o
            on c.organization_id = o.organization_id
    where
        true
        and o.account_id is null
        -- to be replaced in the future once this has been addressed: https://docs.google.com/document/d/1lRj5NeFMdaREeTtGWoLDsKwFIxSZphx10MGZIZGxOiA/edit?tab=t.0#heading=h.j630i4vhgud
        and not regexp_like(o.name, '.*test.*|.*serjio.*|.*deel.*', 'i')
        and c.status = 'in_progress'
    group by 1, 2
),

organizations_w_admin_email_domain as (
    select
        o.organization_id,
        split(trim(admin_email.value), '@')[1]::varchar as admin_email_domain
    from organizations_missing_sf_account as o,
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

profiles_email_domain_infos as (
    select
        split(trim(email), '@')[1]::varchar as profile_email_domain,
        count(*) as nb_profiles,
        count(distinct last_organization_id) as nb_distinct_organizations,
        mode(last_organization_id) as most_frequent_organization_id
    from analytics.core.dim_profile
    where profile_type = 'client'
    group by 1
),

joined as (
    select
        o.organization_id,
        o.nb_distinct_admin_email_domain,
        o.most_frequent_admin_email_domain,
        p.nb_profiles as total_nb_profiles_w_email_domain,
        p.nb_distinct_organizations as nb_distinct_organizations_from_profiles,
        p.most_frequent_organization_id as most_frequent_organization_id_from_profiles
    from organizations_w_most_frequent_admin_email_domain as o
        left join profiles_email_domain_infos as p
            on o.most_frequent_admin_email_domain = p.profile_email_domain
)

select *
from joined
