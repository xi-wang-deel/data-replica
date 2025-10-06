-- stg_sorted_public__business.sql

{{
  config(
    materialized = 'view',
    schema = 'sorted_public',
    tags = ['sorted', 'hourly']
  )
}}

with final as (
    select

        -- IDs
        b.id as business_id,
        b.stripe_customer_id,
        b.assigned_tax_advisor_id,
        b.saltedge_customer_id,
        b.owning_user_id,

        -- Strings
        b.default_vat_exemption_paragraph,
        b.vat_number,
        b.registered_tax_state,
        b.override_email_for_reports,
        -- b.tapfiliate_dashboard_initial_password,
        b.tax_number,
        b.referral_code_received,
        b.profession,
        b.tax_needs_onboarding_question,
        b.referral_code_sent,
        b.country_code,
        b.company_name,
        b.name,
        b.business_legal_type,
        b.default_currency,

        -- Numerics

        -- Booleans
        b.show_tax_credit,
        b.finished_onboarding,
        b.is_self_employed_before_registration_year,
        b.report_vat_when_no_relevant_income_as_small_business_owner,
        b.was_tax_registration_dismissed,
        b.new_tax_advisor_assigned,

        -- Dates
        b.zm_report_start_date,
        b.vat_reports_start_date,
        b.self_employment_start_date,
        b.self_employment_end_date,

        -- Timestamps
        b.created_at,
        b.updated_at,

        -- Semi-structured data
        b.completed_onboarding_steps,
        b.address

    from {{ source('sorted_public', 'business') }} as b
)

select *
from final
