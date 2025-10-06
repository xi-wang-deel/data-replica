-- fincrime_risk_scoring_organization.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'machine_learning',
    tags = ['daily']
) }}

-- Define the scoring column names
{%
    set organization =
    [
        "score_linked_legal_entities",
        "score_number_of_admins",
        "score_number_of_teams",
        "score_company_tier",
        "score_arr_amount"
    ]
%}

{%
    set KYB =
    [
        "score_hq_country",
        "score_screening_status",
        "score_cdd1_review_status",
        "score_cdd2_review_status",
        "score_company_linkedin_url_provided",
        "score_personal_linkedin_url_provided",
        "score_company_website_url_provided",
        "score_industry"
    ]
%}

{%
    set account_verification =
    [
        "score_admin_blocked",
        "score_recent_new_admin"
    ]
%}

{%
    set client_payments =
    [
        "score_has_early_invoice_processing"
    ]
%}

{%
    set sales_trust =
    [
        "score_has_salesforce_account",
        "score_has_csm",
        "score_has_account_owner",
        "score_has_account_onboarding_manager"
    ]
%}

{%
    set client_aggregation =
    [
        "score_client_avg_account_verification",
        "score_client_avg_identity",
        "score_client_avg_contracts",
        "score_client_avg_payments"
    ]
%}

{%
    set scoring_columns =
            organization +
            KYB +
            account_verification +
            client_payments +
            sales_trust +
            client_aggregation
%}

{% set columns_string = scoring_columns | join(', ') %}

-- Risky industries
-- {% set risky_industries = "CASINOS|GAMBLING|ONLINE GAMING|TOBACCO|ADULT ENTERTAINMENT|TRADING|TRADER|INVESTMENTS|FOREX|CANNABIS|DRUGS|COSMETICS|HEALTHCARE" %}

with org_signals as (
    select
        organization_id,
        case when number_of_linked_legal_entities > 2 then 1 else 0 end as score_linked_legal_entities,
        case when country_risk_rating in ('High', 'Extreme') then 1 else 0 end as score_hq_country,
        case when number_of_admins > 3 then 1 else 0 end as score_number_of_admins,
        case when number_of_teams > 10 then 1 else 0 end as score_number_of_teams,
        coalesce(is_admin_blocked::int, 0) as score_admin_blocked,
        case when has_early_invoice_processing = true then -1 else 0 end as score_has_early_invoice_processing,
        case when has_salesforce_account = true then -1 else 1 end as score_has_salesforce_account,
        case when salesforce_company_tier in (1, 2) then -1 else 1 end as score_company_tier,
        case when has_account_onboarding_manager = true then -1 else 1 end as score_has_account_onboarding_manager,
        case when has_account_owner = true then -1 else 1 end as score_has_account_owner,
        case when has_csm = true then -1 else 1 end as score_has_csm,
        case when latest_admin_profile_created_at > dateadd(week, -1, current_date()) then 1 else 0 end as score_recent_new_admin,
        case
            when screening_status = 'APPROVED' then -1
            when screening_status = 'REJECTED' then 1
            else 0
        end as score_screening_status,
        case
            when cdd1_review_status = 'approved' then -1
            when cdd1_review_status = 'rejected' then 1
            else 0
        end as score_cdd1_review_status,
        case
            when cdd2_review_status = 'approved' then -1
            when cdd2_review_status = 'rejected' then 1
            else 0
        end as score_cdd2_review_status,
        case when company_linkedin_url_provided = true then -1 else 1 end as score_company_linkedin_url_provided,
        case when personal_linkedin_url_provided = true then -1 else 1 end as score_personal_linkedin_url_provided,
        case when company_website_url_provided = true then -1 else 1 end as score_company_website_url_provided,
        case when arr_in_usd > pow(10, 6) then -1 else 0 end as score_arr_amount,
        case when regexp_instr(
            upper(industry),
            'Armed Forces|Arts and crafts|Chemical Manufacturing|Chemicals|Farming|Fishery|Food Production|
            Fund-Raising|Gambling & Casinos|Leisure, Travel & Tourism|Luxury Goods & Jewelry|Machinery|
            Maritime|Medical Equipment Manufacturing|Medical Practice|Medical Practices|Mining|
            Mining & Metals|Mining & Metals,Computer Software|Musicians|NPO|Pharmaceutical Manufacturing|
            Philanthropic Fundraising Services|Philanthropy|Photography|Religious Institutions|
            Spectator Sports|Tobacco|Travel Arrangement|Travel Arrangements|Veterinary|
            Non-profit Organization Management|Civic & Social Organization|Travel Arrangements|
            Education Administration Programs|Public Policy|Education Management|Government Relations|
            Political Organization|Financial Technology|Venture Capital & Private Equity|Blockchain Services'
        ) > 0 then 2 else 0 end as score_industry
    from
        {{ ref('fincrime_organization_risk_scoring_features') }}
),

client_summary as (
    select
        mp.organization_id,
        case when avg(cl.account_verification_normalized_risk_score) > 0.6 then 1 else 0 end as score_client_avg_account_verification,
        case when avg(cl.identity_normalized_risk_score) > 0.6 then 1 else 0 end as score_client_avg_identity,
        case when avg(cl.contracts_normalized_risk_score) > 0.6 then 1 else 0 end as score_client_avg_contracts,
        case when avg(cl.client_payments_normalized_risk_score) > 0.6 then 1 else 0 end as score_client_avg_payments
    from
        {{ ref('fincrime_risk_scoring_client') }} as cl
        left join
            {{ ref('base_profile_organization_contract_mapping') }} as mp
            on
                cl.profile_id = mp.profile_id
    group by
        mp.organization_id
)

-- All information to be present in table - represents the risk scoring
select
    -- Information
    os.organization_id,
    {{ columns_string }},
    {{ normalized_sum_of_columns(organization, 'organization_normalized_risk_score') }},
    {{ normalized_sum_of_columns(KYB, 'kyb_normalized_risk_score') }},
    {{ normalized_sum_of_columns(account_verification, 'account_verification_normalized_risk_score') }},
    {{ normalized_sum_of_columns(client_payments, 'client_payments_normalized_risk_score') }},
    {{ normalized_sum_of_columns(sales_trust, 'sales_trust_normalized_risk_score') }},
    {{ normalized_sum_of_columns(client_aggregation, 'client_aggregation_normalized_risk_score') }},
    {{ normalized_sum_of_columns(scoring_columns, 'normalized_risk_score') }}
from
    org_signals as os
    left join client_summary as cs
        on os.organization_id = cs.organization_id
