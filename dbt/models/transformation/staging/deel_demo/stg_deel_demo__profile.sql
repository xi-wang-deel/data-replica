-- stg_deel_demo__profile.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_demo',
    unique_key = 'profile_id',
    tags = ['hourly', 'demo']
  )
}}

with final as (
    select
        -- IDs
        id as demo_profile_id,
        last_organization_id,
        address_id,
        icp_id,
        company_id,
        user_id,
        employee_external_id,
        employee_details_id,
        stripe_customer_id,
        stripe_gb_customer_id,
        public_id,

        -- Strings
        signature,
        email,
        pic_url,
        username,
        timezone,
        currency
            as country,
        phone,
        kyc,
        citizen,
        preferred_name,
        signature_url,
        job_title,
        invitation_message,
        profile_type,
        icp_name,
        first_name,
        middle_name,
        last_name,
        electronic_payment_consent,
        name,
        current_onboarding_step,
        compliance_review,
        referral_gift_country,

        -- Numerics
        deel_fee_percent,
        last_team,
        flags,
        personal_team,

        -- Booleans
        has_booked_demo,
        is_shield_provider,
        global_payroll_agent as is_global_payroll_agent,
        is_own_shareholder,
        is_eor,
        employee as is_employee,
        auto_approve_withdrawal as is_auto_approve_withdrawal,
        date_of_birth_consent as has_date_of_birth_consent,
        has_accepted_get_hired_program,
        is_financial_data_hidden,
        is_internal_icp,
        is_auto_pay_enabled,
        is_auto_withdraw_enabled,
        paper_tax_form as is_paper_tax_form,
        _fivetran_deleted,

        -- Dates
        electronic_payment_consent_date,
        current_onboarding_step_date,
        book_demo_date,

        -- Timestamps
        updated_at,
        last_login as last_login_at,
        archived_at,
        created_at,
        dob as dob_at,
        _fivetran_synced,

        -- Semi-structured data
        icp_ids,
        dashboard,
        company,
        data

    from {{ source('demo_public', 'profile') }}
    where
        _fivetran_deleted = false
)

select *
from final
