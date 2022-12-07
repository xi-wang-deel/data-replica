--stg_salesforce_legalpad__contact.sql

{{
  config(
    materialized = 'view',
    schema = 'salesforce_legalpad',
    tags = ['legalpad']
  )
}}

with source as (
    select
        -- ids
        id as contact_id,
        owner_id as owner_id,
        created_by_id,
        account_id,
        last_modified_by_id,
        sdr_owner_c,
        referred_by_c,

        -- strings
        name,
        first_name,
        last_name,
        email,
        phone,
        title,
        type_c,
        sql_c,
        lead_source,
        birthdate,
        department,
        description,
        no_show_cp_c,
        sdr_status_c,
        birth_country_c,
        job_title_new_c,
        referral_link_c,
        how_can_we_help_c,
        meeting_type_cp_c,
        original_source_c,
        original_source_drilldown_1_c,
        original_source_drilldown_2_c,
        tracking_expiry_c,
        chilipiper_queue_c,
        eu_resident_gdpr_c,
        linkedin_profile_c,
        referrer_s_email_c,
        booking_status_cp_c,
        chilipiper_router_c,
        techstars_program_c,
        distro_assigned_cp_c,
        accelerator_program_c,
        last_distro_route_cp_c,
        spouse_birth_country_c,
        amount_raised_picklist_c,
        venture_backed_founder_c,
        citizenship_nationality_c,
        most_recent_lp_an_type_iv_c,
        no_company_representative_c,
        pending_an_upcoming_event_c,
        most_recent_lp_an_type_niv_c,
        owns_more_than_50_of_shares_c,
        how_did_you_discover_legalpad_c,
        mailing_street,
        mailing_city,
        mailing_state,
        mailing_country,

        -- booleans
        has_i_485_c,
        approved_eb_c,
        has_iv_case_c,
        is_email_bounced,
        i_485_approved_c,
        has_opted_out_of_email,
        currently_has_visa_c,

        -- numerics
        lead_score_c,
        amount_raised_c,
        sdr_lead_score_c,

        -- dates
        created_date,
        last_viewed_date,
        system_modstamp,
        last_activity_date,
        last_modified_date,
        meeting_scheduled_date_c,
        most_recent_lp_an_date_iv_c,
        most_recent_lp_an_date_niv_c,
        most_recent_niv_case_created_c,
        self_reported_visa_expiry_date_c,
        most_recent_lp_an_expiry_date_niv_c

    from {{ source('salesforce_legalpad', 'contact') }}
    where
        is_deleted = false
    )

select *
from source
