-- outbound_salesforce_contact_admin.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    unique_key = 'email',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'outbound_salesforce',
    on_schema_change = 'sync_all_columns',
    tags = ['salesforce']
) }}

with salesforce_contacts as (
    select * from {{ ref('stg_salesforce_deel__contacts') }}
),

salesforce_accounts as (
    select * from {{ ref('stg_salesforce_deel__accounts') }}
),

admin_org_account_mapping as (
    select * from {{ ref('stg_deel_public__salesforce_accounts') }}
),

account_users as (
    select * from {{ ref('int_account_users') }}
),

profiles as (
    select
        *,
        case when org_role_latest = 'ORGANIZATION_ADMIN' or poc_type is not null then 1 else 0 end as profile_priority
    from {{ ref('int_profile') }}
    where
        profile_type = 'client'
        and name ilike '%test%' = false
        and email ilike any ('%test%', '%deel%', '%archived', '%archived') = false
),

profiles_deduped as (
    select
        aoam.sf_account_id as account_id,
        sa.account_owner_id,
        ip.profile_id,
        ip.first_name,
        ip.last_name,
        lower(ip.email) as email,
        ip.phone_number,
        ip.job_title,
        ip.poc_type,
        case
            when ip.org_role_latest = 'ORGANIZATION_ADMIN' then 'Deel Admin - Organization Admin'
            else 'Deel Admin - Other'
        end as contact_source,
        'Customer' as status,
        'Deel-Admin' as lead_source,
        current_timestamp as updated_at
    from profiles as ip
        inner join admin_org_account_mapping as aoam
            on ip.last_organization_id = aoam.organization_id
        inner join salesforce_accounts as sa
            on aoam.sf_account_id = sa.account_id
        inner join account_users as au
            on lower(ip.email) = au.account_user_email
    where aoam.sf_account_id is not null
    qualify row_number() over (partition by lower(ip.email) order by ip.profile_priority desc, ip.created_at asc) = 1
),

final as (
    select pd.*
    from
        profiles_deduped as pd
        left join salesforce_contacts as sc
            on pd.email = sc.email
    where sc.email is null
)

select * from final
