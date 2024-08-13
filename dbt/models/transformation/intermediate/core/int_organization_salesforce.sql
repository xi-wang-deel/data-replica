-- int_organization_salesforce

{{ config(
    materialized = 'view',
    schema = 'core',
    tags = ['salesforce', 'core']
) }}

/*
    TODO: This model represents the salesforce portion of dim_organization. For ease of migration we kept some legacy
    logic (possibly outdated field, strange logic for partner_ref_code, multiple joins to Salesforce Users that should
    probably happen in the BI layer). We should revise this as we c

 */

with salesforce_users as (
    select *
    from {{ ref('stg_salesforce_deel__users') }}
),

partner_ref_codes as (
    select distinct
        accounts.account_id,
        first_value(coalesce(
            leads.partner_lead_source,
            opportunities.partner_lead_source,
            accounts.partner_ref_code
        )) ignore nulls
            over (partition by accounts.account_id order by opportunities.opportunity_created_at asc)
            as partner_ref_code
    from
        {{ ref('stg_salesforce_deel__accounts') }} as accounts
        left join {{ ref('stg_salesforce_deel__opportunities') }} as opportunities
            on accounts.account_id = opportunities.account_id
        left join {{ ref('stg_salesforce_deel__leads') }} as leads
            on opportunities.opportunity_id = leads.opportunity_id
),

final as (
    select
        salesforce_accounts_platform.organization_id,
        salesforce_accounts.account_id,
        salesforce_accounts.account_owner_id as owner_id,
        salesforce_accounts.csm_id,
        salesforce_accounts.sdr_owner_id,
        salesforce_accounts.account_onboarding_manager_id as sf_onboarding_manager_id,
        salesforce_accounts.account_main_poc_contact_id as sf_main_poc_id,
        salesforce_accounts.account_name,
        salesforce_accounts.account_type,
        salesforce_accounts.account_website as website,
        coalesce(salesforce_accounts.billing_country_code, 'Unknown') as billing_country_code,
        salesforce_accounts.account_source as source,
        salesforce_accounts.account_company_size_segment as company_segment,
        case
            when salesforce_accounts.account_company_size = '1-50' then '1. Lower SMB: 1-50'
            when salesforce_accounts.account_company_size = '51-200' then '2. Upper SMB: 51-200'
            when salesforce_accounts.account_company_size = '201-2000' then '3. MM: 201-2000'
            when salesforce_accounts.account_company_size = '2000+' then '4. Ent: 2000+'
            else 'No SF Data'
        end as company_size_segment,
        salesforce_accounts.account_csm_segment,
        salesforce_accounts.account_industry as industry,
        account_owners.name as account_owner,
        account_owners.email as account_owner_email,
        account_owners.region as account_owner_region,
        account_owners.sub_region as account_owner_sub_region,
        account_owners.segment as account_owner_segment,
        account_owners.team as account_owner_team,
        onboarding_managers.name as sf_onboarding_manager_name,
        csm.name as csm,
        csm.email as csm_email,
        sdr.name as sdr_owner,
        sdr.email as sdr_owner_email,
        alliance_source_accounts.account_name as alliance_account_name,
        salesforce_accounts.total_workforce,
        salesforce_accounts.total_workforce_nam,
        salesforce_accounts.total_workforce_latam,
        salesforce_accounts.total_workforce_emea,
        salesforce_accounts.total_workforce_apac,
        alliance_managers.name as alliance_manager,
        salesforce_accounts_platform.credit_control_email,
        salesforce_accounts.cs_customer_tier,
        salesforce_accounts.main_poc_territory,
        salesforce_accounts.vitally_onboarding_status as sf_onboarding_status,
        salesforce_accounts.vitally_target_first_payment_date as target_first_payment_date,
        salesforce_accounts.account_stage as sf_stage,
        partner_ref_codes.partner_ref_code,
        salesforce_accounts.account_initial_mrr
    from
        {{ ref('stg_deel_public__salesforce_accounts') }} as salesforce_accounts_platform
        left join {{ ref('base_salesforce_deel__accounts') }} as salesforce_accounts
            on salesforce_accounts_platform.sf_account_id = salesforce_accounts.account_id
        left join {{ ref('stg_salesforce_deel__accounts') }} as alliance_source_accounts
            on salesforce_accounts.alliance_source_account_id = alliance_source_accounts.account_id
        left join salesforce_users as alliance_managers
            on
                salesforce_accounts.account_alliance_manager_id = alliance_managers.user_id
        left join salesforce_users as account_owners
            on
                salesforce_accounts.account_owner_id = account_owners.user_id
        left join salesforce_users as csm
            on
                salesforce_accounts.csm_id = csm.user_id
        left join salesforce_users as onboarding_managers
            on
                salesforce_accounts.account_onboarding_manager_id = onboarding_managers.user_id
        left join salesforce_users as sdr
            on
                salesforce_accounts.sdr_owner_id = sdr.user_id
        left join partner_ref_codes
            on salesforce_accounts.account_id = partner_ref_codes.account_id
)

select * from final
