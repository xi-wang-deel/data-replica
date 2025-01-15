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
)


select *
from organizations_w_most_frequent_admin_email_domain
