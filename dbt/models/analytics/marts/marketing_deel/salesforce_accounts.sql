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

accounts_daily as (
    select * from {{ ref('int_salesforce_accounts_daily') }}
),

partnership_managers as (
    select * from {{ ref('int_partnership_managers') }}
),

final as (
    select
        -- IDs
        a.account_id,
        a.organization_id,
        a.account_owner_id as account_owner_id_current,
        ad.account_owner_id as account_owner_id_account_creation,
        ad.account_onboarding_manager_id,
        a.account_alliance_manager_id,
        a.record_type_id,
        pm.partnership_manager_id,
        pm.partnership_team_opportunity_id,
        pm.opportunity_team_partnership_manager_id,
        pm.account_team_partnership_manager_id,
        pm.true_partner_manager_id,

        -- Strings
        a.account_name,
        a.account_website,
        a.account_csm_segment,
        a.account_billing_country_name,
        a.account_type,
        a.partner_ref_code,
        a.partner_type,
        a.partner_priority,
        pm.ref_code_partner_priority,
        a.account_company_size,
        a.account_company_size_segment,
        a.account_industry,
        a.owned_entities,

        -- Numerics
        a.account_initial_mrr,

        -- Booleans
        a.is_reseller,

        -- Timestamps
        a.account_created_at
    from
        accounts a
        left join accounts_daily ad
            on a.account_id = ad.account_id
            and a.account_created_at::date = ad.partition_date
        left join partnership_managers pm
            on a.account_id = pm.account_id
)

select * from final
