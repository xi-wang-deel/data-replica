-- stg_deel_public_stream__profile

{{
  config(
    materialized = 'view',
    schema = 'deel_public_stream',
    tags = ['ddd_source', 'estuary_staging']
  )
}}

with final as (
    select
        -- Primary Key
        id as profile_id,

        -- IDs
        salesforce_account_id,
        user_id,
        is_mobility_individual_profile,
        icp_id,
        is_shield_provider,
        stripe_gb_customer_id,
        company_id,
        current_legal_entity_id,
        last_organization_id,
        is_financial_data_hidden,
        public_id,
        icp_ids,
        address_id,
        middle_name,
        employee_details_id,
        employee_external_id,
        stripe_customer_id,

        -- Strings
        electronic_payment_consent,
        signature,
        timezone,
        referral_gift_country,
        kyc,
        preferred_first_name,
        pic_url,
        compliance_review,
        currency,
        job_title,
        "_meta/op" as meta_op,
        icp_name,
        first_name,
        icp_type,
        preferred_last_name,
        profile_type,
        daas_worker_consent,
        invitation_message,
        country,
        preferred_name,
        email,
        current_onboarding_step,
        signature_url,
        last_name,
        preferred_date_picker_format,
        citizen,
        phone,
        username,

        -- Generate column which is not tracked through fivetran, Data Team needs to maintain this logic to align with postgres deel_public.profiles.
        case
            when (nullif(last_name, ''::text) is null)
                then
                    case
                        when (nullif(middle_name, ''::text) is null) then first_name
                        else ((first_name || ' '::text) || middle_name)
                    end
            when (nullif(first_name, ''::text) is null)
                then
                    case
                        when (nullif(last_name, ''::text) is null) then middle_name
                        else ((middle_name || ' '::text) || last_name)
                    end
            when (nullif(middle_name, ''::text) is null)
                then
                    case
                        when (nullif(first_name, ''::text) is null) then last_name
                        else ((first_name || ' '::text) || last_name)
                    end
            else ((((first_name || ' '::text) || middle_name) || ' '::text) || last_name)
        end as name_generated,

        iff(name_generated = 'Deel', name_generated || ' ' || country, name_generated) as name,

        -- Numerics
        flags,
        deel_fee_percent,
        last_team,
        personal_team,

        -- Booleans
        is_internal_icp,
        global_payroll_agent,
        auto_approve_withdrawal,
        paper_tax_form,
        employee,
        has_accepted_get_hired_program,
        is_auto_pay_enabled,
        date_of_birth_consent,
        is_eor,
        is_auto_withdraw_enabled,
        is_own_shareholder,
        has_booked_demo,

        -- Dates

        -- Timestamps

        -- Semi-structured data
        company,

        dashboard,
        data,

        -- Other
        daas_worker_consent_date,
        book_demo_date,
        dob,
        electronic_payment_consent_date,
        current_onboarding_step_date,
        created_at,
        flow_published_at,
        updated_at,
        archived_at,
        last_login

    from {{ source('deel_public_stream', 'profile_live') }}
    where meta_op != 'd'
)

select *
from final
