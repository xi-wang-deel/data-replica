-- fincrime_organization_risk_scoring_features_history.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    schema = 'machine_learning',
    tags = ['monthly'],
    on_schema_change='sync_all_columns',
    full_refresh = false,
    post_hook = ['delete from {{this}} where saved_at < dateadd(month, -7, current_date)']
) }}

select
    organization_id,
    number_of_admins,
    number_of_teams,
    has_early_invoice_processing,
    headquarters_country,
    country_risk_rating,
    is_admin_blocked,
    number_of_blocked_ic,
    salesforce_company_tier,
    has_account_onboarding_manager,
    has_account_owner,
    account_company_size,
    has_salesforce_account,
    cdd1_review_status,
    cdd1_reject_reason,
    company_linkedin_url_provided,
    personal_linkedin_url_provided,
    company_website_url_provided,
    cdd2_review_status,
    cdd2_reject_reason,
    arr_in_usd,
    total_number_of_contracts,
    number_of_active_contracts,
    number_of_aborted_contracts,
    rate_of_eor_contracts,
    rate_of_null_scopes,
    rate_of_overdue_payment_cycles,
    number_of_linked_legal_entities,
    current_timestamp(2) as saved_at
from
    {{ ref('fincrime_organization_risk_scoring_features') }}
