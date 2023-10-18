-- salesforce_accounts.sql

{{ config(
    schema = 'marketing',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = 'table',
    tags = ['salesforce']
) }}

with accounts as (
    select * from {{ ref('stg_salesforce_deel__accounts') }}
),

opportunities as (
    select * from {{ ref('stg_salesforce_deel__opportunities') }}
),

contact_roles as (
    select * from {{ ref('stg_salesforce_deel__opportunity_contact_roles') }}
),

accounts_daily as (
    select * from {{ ref('int_salesforce_accounts_daily') }}
),

partnership_managers as (
    select * from {{ ref('int_partnership_managers') }}
),

contacts as (
    select
        opportunities.account_id,
        count(distinct contact_roles.contact_id) as num_contacts
    from
        opportunities
        inner join contact_roles
            on opportunities.opportunity_id = contact_roles.opportunity_id
    group by 1
),

final as (
    select
        -- IDs
        accounts.account_id,
        accounts.organization_id,
        accounts.account_owner_id as account_owner_id_current,
        accounts_daily.account_owner_id as account_owner_id_account_creation,
        accounts_daily.account_onboarding_manager_id,
        accounts.account_alliance_manager_id,
        accounts.record_type_id,
        partnership_managers.partnership_manager_id,
        partnership_managers.partnership_team_opportunity_id,
        partnership_managers.opportunity_team_partnership_manager_id,
        partnership_managers.account_team_partnership_manager_id,
        partnership_managers.true_partner_manager_id,

        -- Strings
        accounts.account_name,
        accounts.account_website,
        accounts.account_csm_segment,
        accounts.account_billing_country_name,
        accounts.account_type,
        accounts.partner_ref_code,
        accounts.partner_type,
        accounts.partner_priority,
        partnership_managers.ref_code_partner_priority,
        accounts.account_company_size,
        accounts.account_company_size_segment,
        accounts.account_industry,
        accounts.owned_entities,

        -- Numerics
        accounts.account_initial_mrr,
        contacts.num_contacts,

        -- Booleans
        accounts.is_reseller,

        -- Timestamps
        accounts.account_created_at
    from
        accounts
        left join accounts_daily
            on accounts.account_id = accounts_daily.account_id
            and accounts.account_created_at::date = accounts_daily.partition_date
        left join partnership_managers
            on accounts.partner_account_id = partnership_managers.account_id
        left join contacts
            on accounts.account_id = contacts.account_id
)

select * from final
