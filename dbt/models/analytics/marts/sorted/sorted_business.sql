-- sorted_business.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'sorted_public',
    tags = ['sorted','hourly']
  )
}}


select

    -- IDs
    business_id,
    stripe_customer_id,
    assigned_tax_advisor_id,
    saltedge_customer_id,
    owning_user_id,

    -- Strings
    default_vat_exemption_paragraph,
    vat_number,
    registered_tax_state,
    override_email_for_reports,
    -- b.tapfiliate_dashboard_initial_password,
    tax_number,
    referral_code_received,
    profession,
    tax_needs_onboarding_question,
    referral_code_sent,
    country_code,
    company_name,
    name,
    business_legal_type,
    default_currency,

    -- Numerics

    -- Booleans
    show_tax_credit,
    finished_onboarding,
    is_self_employed_before_registration_year,
    report_vat_when_no_relevant_income_as_small_business_owner,
    was_tax_registration_dismissed,
    new_tax_advisor_assigned,

    -- Dates
    zm_report_start_date,
    vat_reports_start_date,
    self_employment_start_date,
    self_employment_end_date,

    -- Timestamps
    created_at,
    updated_at

from {{ ref('stg_sorted_public__business') }}
