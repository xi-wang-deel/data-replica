-- int_organization_salesforce.sql

{{ config(
    materialized = 'table',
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
    from {{ ref('int_salesforce_users') }}
),

account_enriched as (
    select * from {{ ref('int_account_enriched') }}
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

denormalized_accounts as (
    select
        sa_platform.organization_id,
        salesforce_accounts.account_id,
        salesforce_accounts.account_owner_id as owner_id,
        salesforce_accounts.csm_id,
        salesforce_accounts.sdr_owner_id,
        salesforce_accounts.deel_it_sdr_account_owner_id,
        salesforce_accounts.deel_it_solutions_consultant_id,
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
            when salesforce_accounts.account_company_size in ('51-200', 'SMB') then '2. Upper SMB: 51-200'
            when salesforce_accounts.account_company_size in ('201-2000', 'MM') then '3. MM: 201-2000'
            when salesforce_accounts.account_company_size in ('2000+', 'ENT') then '4. Ent: 2000+'
            else 'No SF Data'
        end as company_size_segment,
        salesforce_accounts.account_csm_segment,
        salesforce_accounts.account_industry as industry,
        account_owners.name as account_owner,
        account_owners.email as account_owner_email,
        account_owners.region as account_owner_region,
        account_owners.sub_region as account_owner_sub_region,
        account_owners.segment as account_owner_segment,
        account_owners.sub_segment as account_owner_sub_segment,
        account_owners.manager as account_owner_manager_name,
        account_owners.access_email_route as account_owner_management_email_chain,
        onboarding_managers.name as sf_onboarding_manager_name,
        csm.name as csm,
        csm.email as csm_email,
        csm.access_email_route as csm_management_email_chain,
        sdr.name as sdr_owner,
        sdr.email as sdr_owner_email,
        as_accounts.account_name as alliance_account_name,
        salesforce_accounts.total_workforce,
        salesforce_accounts.total_workforce_nam,
        salesforce_accounts.total_workforce_latam,
        salesforce_accounts.total_workforce_emea,
        salesforce_accounts.total_workforce_apac,
        alliance_managers.name as alliance_manager,
        sa_platform.credit_control_email,
        salesforce_accounts.cs_customer_tier,
        salesforce_accounts.main_poc_territory,
        salesforce_accounts.ae_territory_designation,
        salesforce_accounts.vitally_onboarding_status as sf_onboarding_status,
        salesforce_accounts.vitally_target_first_payment_date as target_first_payment_date,
        salesforce_accounts.account_stage as sf_stage,
        partner_ref_codes.partner_ref_code,
        salesforce_accounts.account_initial_mrr,
        salesforce_accounts.crediting_window_exception_days,
        salesforce_accounts.is_opted_out_of_reference_participation,
        deel_it_sdr.name as deel_it_sdr_owner,
        deel_it_sdr.email as deel_it_sdr_email,
        dits_consultant.name as deel_it_solution_consultant,
        dits_consultant.email as deel_it_solution_consultant_email,
        mobility_sdr.name as mobility_sdr_account_owner,
        mobility_sdr.email as mobility_sdr_account_owner_email,
        salesforce_accounts.linkedin_url,
        account_enriched.account_access_email_chain,
        deel_it_csm.name as deel_it_csm_owner,
        deel_it_csm.email as deel_it_csm_email,
        salesforce_accounts.account_tags,
        salesforce_accounts.hris_solutions_consultant_id,
        hris_sc.name as hris_solutions_consultant_name,
        hris_sc.email as hris_solutions_consultant_email

    from
        {{ ref('stg_deel_public__salesforce_accounts') }} as sa_platform
        left join {{ ref('base_salesforce_deel__accounts') }} as salesforce_accounts
            on sa_platform.sf_account_id = salesforce_accounts.account_id
        left join account_enriched
            on sa_platform.sf_account_id = account_enriched.account_id
        left join {{ ref('stg_salesforce_deel__accounts') }} as as_accounts
            on salesforce_accounts.alliance_source_account_id = as_accounts.account_id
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
        left join salesforce_users as deel_it_sdr
            on
                salesforce_accounts.deel_it_sdr_account_owner_id = deel_it_sdr.user_id
        left join salesforce_users as dits_consultant
            on
                salesforce_accounts.deel_it_solutions_consultant_id = dits_consultant.user_id
        left join salesforce_users as mobility_sdr
            on
                salesforce_accounts.mobility_sdr_account_owner_id = mobility_sdr.user_id
        left join salesforce_users as deel_it_csm
            on
                salesforce_accounts.deel_it_csm_id = deel_it_csm.user_id
        left join salesforce_users as hris_sc
            on
                salesforce_accounts.hris_solutions_consultant_id = hris_sc.user_id

),

hofy_accounts as (

    select
        organization_id,
        name,
        created_at,
        region,
        sub_region,
        account_company_segment,
        account_company_size_segment
    from {{ ref('int_deel_it_hofy_deel_org_mappings') }}
    where match_type = 'unmatched'

),

final as (

    select
        organization_id,
        account_id,
        owner_id,
        csm_id,
        sdr_owner_id,
        deel_it_sdr_account_owner_id,
        deel_it_solutions_consultant_id,
        sf_onboarding_manager_id,
        sf_main_poc_id,
        account_name,
        account_type,
        website,
        billing_country_code,
        source,
        company_segment,
        company_size_segment,
        account_csm_segment,
        industry,
        account_owner,
        account_owner_email,
        account_owner_region,
        account_owner_sub_region,
        account_owner_segment,
        account_owner_sub_segment,
        account_owner_manager_name,
        account_owner_management_email_chain,
        sf_onboarding_manager_name,
        csm,
        csm_email,
        csm_management_email_chain,
        sdr_owner,
        sdr_owner_email,
        deel_it_sdr_owner,
        deel_it_sdr_email,
        deel_it_solution_consultant,
        deel_it_solution_consultant_email,
        mobility_sdr_account_owner,
        mobility_sdr_account_owner_email,
        alliance_account_name,
        total_workforce,
        total_workforce_nam,
        total_workforce_latam,
        total_workforce_emea,
        total_workforce_apac,
        alliance_manager,
        credit_control_email,
        cs_customer_tier,
        main_poc_territory,
        ae_territory_designation,
        sf_onboarding_status,
        target_first_payment_date,
        sf_stage,
        partner_ref_code,
        account_initial_mrr,
        crediting_window_exception_days,
        is_opted_out_of_reference_participation,
        linkedin_url,
        account_access_email_chain,
        deel_it_csm_owner,
        deel_it_csm_email,
        account_tags,
        hris_solutions_consultant_id,
        hris_solutions_consultant_name,
        hris_solutions_consultant_email
    from denormalized_accounts

    union all

    select
        organization_id,
        null as account_id,
        null as owner_id,
        null as csm_id,
        null as sdr_owner_id,
        null as deel_it_sdr_account_owner_id,
        null as deel_it_solutions_consultant_id,
        null as sf_onboarding_manager_id,
        null as sf_main_poc_id,
        name as account_name,
        null as account_type,
        null as website,
        null as billing_country_code,
        null as source,
        account_company_segment as company_segment,
        account_company_size_segment as company_size_segment,
        null as account_csm_segment,
        null as industry,
        null as account_owner,
        null as account_owner_email,
        region as account_owner_region,
        sub_region as account_owner_sub_region,
        account_company_segment as account_owner_segment,
        null as account_owner_sub_segment,
        null as account_owner_manager_name,
        null as account_owner_management_email_chain,
        null as sf_onboarding_manager_name,
        null as csm,
        null as csm_email,
        null as csm_management_email_chain,
        null as sdr_owner,
        null as sdr_owner_email,
        null as deel_it_sdr_owner,
        null as deel_it_sdr_email,
        null as deel_it_solution_consultant,
        null as deel_it_solution_consultant_email,
        null as mobility_sdr_account_owner,
        null as mobility_sdr_account_owner_email,
        null as alliance_account_name,
        null as total_workforce,
        null as total_workforce_nam,
        null as total_workforce_latam,
        null as total_workforce_emea,
        null as total_workforce_apac,
        null as alliance_manager,
        null as credit_control_email,
        null as cs_customer_tier,
        null as main_poc_territory,
        null as ae_territory_designation,
        null as sf_onboarding_status,
        null as target_first_payment_date,
        null as sf_stage,
        null as partner_ref_code,
        null as account_initial_mrr,
        null as crediting_window_exception_days,
        null as is_opted_out_of_reference_participation,
        null as linkedin_url,
        null as account_access_email_chain,
        null as deel_it_csm_owner,
        null as deel_it_csm_email,
        null as account_tags,
        null as hris_solutions_consultant_id,
        null as hris_solutions_consultant_name,
        null as hris_solutions_consultant_email
    from hofy_accounts

)


select * from final
