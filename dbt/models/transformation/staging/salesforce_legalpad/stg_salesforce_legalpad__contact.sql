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
        sdr_owner_c as sdr_owner,
        referred_by_c as referred_by,

        -- strings
        name,
        first_name,
        last_name,
        email,
        phone,
        title,
        type_c as type,
        sql_c as sql,
        lead_source,
        birthdate,
        department,
        description,
        no_show_cp_c as no_show_cp,
        sdr_status_c as sdr_status,
        birth_country_c as birth_country,
        job_title_new_c as job_title,
        referral_link_c as referral_link,
        how_can_we_help_c as how_can_we_help,
        meeting_type_cp_c as meeting_type_cp,
        original_source_c as original_source,
        original_source_drilldown_1_c as original_source_drilldown_1,
        original_source_drilldown_2_c as original_source_drilldown_2,
        tracking_expiry_c as tracking_expiry,
        chilipiper_queue_c as chilipiper_queue,
        eu_resident_gdpr_c as eu_resident_gdpr,
        linkedin_profile_c as linkedin_profile,
        referrer_s_email_c as referrer_s_email,
        booking_status_cp_c as booking_status_cp,
        chilipiper_router_c as chilipiper_router,
        techstars_program_c as techstars_program,
        distro_assigned_cp_c as distro_assigned_cp,
        accelerator_program_c as accelerator_program,
        last_distro_route_cp_c as last_distro_route_cp,
        spouse_birth_country_c as spouse_birth_country,
        amount_raised_picklist_c as amount_raised_picklist,
        venture_backed_founder_c as venture_backed_founder,
        citizenship_nationality_c as citizenship_nationality,
        most_recent_lp_an_type_iv_c as most_recent_lp_an_type_iv,
        no_company_representative_c as no_company_representative,
        pending_an_upcoming_event_c as pending_an_upcoming_event,
        most_recent_lp_an_type_niv_c as most_recent_lp_an_type_niv,
        owns_more_than_50_of_shares_c as owns_more_than_50_of_shares,
        how_did_you_discover_legalpad_c as how_did_you_discover_legalpad,
        mailing_street,
        mailing_city,
        mailing_state,
        mailing_country,

        -- booleans
        has_i_485_c as has_i_485,
        approved_eb_c as approved_eb,
        has_iv_case_c as has_iv_case,
        is_email_bounced,
        i_485_approved_c as i_485_approved,
        has_opted_out_of_email,
        currently_has_visa_c as currently_has_visa,

        -- numerics
        lead_score_c as lead_score,
        amount_raised_c as amount_raised,
        sdr_lead_score_c as sdr_lead_score,

        -- dates
        created_date,
        last_viewed_date,
        system_modstamp,
        last_activity_date,
        last_modified_date,
        meeting_scheduled_date_c as meeting_scheduled_date,
        most_recent_lp_an_date_iv_c as most_recent_lp_an_date_iv,
        most_recent_lp_an_date_niv_c as most_recent_lp_an_date_niv,
        most_recent_niv_case_created_c as most_recent_niv_case_created,
        self_reported_visa_expiry_date_c as self_reported_visa_expiry_date,
        most_recent_lp_an_expiry_date_niv_c as most_recent_lp_an_expiry_date_niv

    from {{ source('salesforce_legalpad', 'contact') }}
    where
        is_deleted = false
    )

select *
from source
