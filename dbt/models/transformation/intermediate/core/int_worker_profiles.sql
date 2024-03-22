-- int_worker_profiles.sql

{{ config(
    materialized = 'table',
    schema = 'core',
    tags = ['hourly', 'core']
) }}

-- Select all types of worker profiles (ic, eor, hris, global payroll, peo)
with worker_profiles as (
    select
        *
        exclude (profile_type),
        -- creating a worker_profile_type as it takes 2 steps to get the eor worker profiles and this is causing misconceptions
        -- (profile_type = contractor and is_employee = true)
        iff(is_employee, 'employee', profile_type) as worker_profile_type
    from
        {{ ref('int_profile') }}
    where profile_type in ('contractor', 'direct_employee', 'hris_direct_employee', 'peo_employee')
),

final as (
    select
    -- IDs
        profile_id,
        profile_uuid,
        user_id,
        team_id,
        last_organization_id,
        company_personal_id,
        last_sf_contact_id,
        card_user_id,

        -- Strings
        worker_profile_type,
        first_name,
        middle_name,
        last_name,
        username,
        name,
        email,
        job_title,
        domain,
        domain_type,
        country,
        timezone,
        citizen_country,
        residential_country,
        tax_residence_country,
        residential_province,
        city,
        street,
        zip,
        phone_number,
        age_bracket,
        age_bracket_year,
        kyc,
        legal_company_name,
        company_country,
        company_province,
        company_city,
        company_zip,
        company_street,
        company_timezone,
        company_tax_id,
        company_personal_citizen,
        company_personal_id_type,
        team_status,
        org_status,
        team_role_latest,
        org_role_latest,
        onboarding_status,
        advance_user_type,
        user_source_type,
        preferred_withdrawal_method,
        preferred_withdrawal_currency,

        -- Numbers
        age,
        total_advances,
        total_contractor_uploaded_files,

        -- Booleans
        is_compliance_review_confirmed,
        first_time_invoice_review_status,
        has_accepted_get_hired_program,
        is_opportunity_with_that_domain,
        is_first_profile_with_domain,
        is_self_signup,
        is_deel_card_user,
        has_active_deel_card,
        is_active_deel_card_user,
        is_contractor_blocked,
        employee_has_contractor_profile,
        is_deel_community_user,
        is_deel_hr_enabled,
        is_global_payroll_enabled,
        is_eligible_for_advance,

        -- Dates
        birth_date::date as birth_date,

        -- Timestamps
        created_at,
        last_paid_invoice,
        last_login,
        first_client_invoice_at,
        last_email_login_at,
        email_onboarded_at,
        got_deel_card_at,
        profile_blocked_at,
        archived_at

    from
        worker_profiles
)

select *
from final
