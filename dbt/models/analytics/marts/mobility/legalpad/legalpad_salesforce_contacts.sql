-- legalpad_salesforce_contacts.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'sales_legalpad',
    unique_key = 'contact_id',
    tags = ['legalpad']
  )
}}

with final as (
    select
        -- ids
        contact_id,
        owner_id,
        created_by_id,
        account_id,
        last_modified_by_id,
        sdr_owner,
        referred_by,

        -- strings
        name,
        first_name,
        last_name,
        email,
        phone,
        title,
        type,
        sql,
        lead_source,
        birthdate,
        department,
        description,
        no_show_cp,
        sdr_status,
        birth_country,
        job_title,
        referral_link,
        how_can_we_help,
        meeting_type_cp,
        original_source,
        original_source_drilldown_1,
        original_source_drilldown_2,
        tracking_expiry,
        chilipiper_queue,
        eu_resident_gdpr,
        linkedin_profile,
        referrer_s_email,
        booking_status_cp,
        chilipiper_router,
        techstars_program,
        distro_assigned_cp,
        accelerator_program,
        last_distro_route_cp,
        spouse_birth_country,
        amount_raised_picklist,
        venture_backed_founder,
        citizenship_nationality,
        most_recent_lp_an_type_iv,
        no_company_representative,
        pending_an_upcoming_event,
        most_recent_lp_an_type_niv,
        owns_more_than_50_of_shares,
        how_did_you_discover_legalpad,
        mailing_street,
        mailing_city,
        mailing_state,
        mailing_country,

        -- booleans
        has_i_485,
        approved_eb,
        has_iv_case,
        is_email_bounced,
        i_485_approved,
        has_opted_out_of_email,
        currently_has_visa,

        -- numerics
        lead_score,
        amount_raised,
        sdr_lead_score,

        -- dates
        created_date,
        last_viewed_date,
        system_modstamp,
        last_activity_date,
        last_modified_date,
        meeting_scheduled_date,
        most_recent_lp_an_date_iv,
        most_recent_lp_an_date_niv,
        most_recent_niv_case_created,
        self_reported_visa_expiry_date,
        most_recent_lp_an_expiry_date_niv
    from
        {{ ref("stg_salesforce_legalpad__contact") }}
)

select *
from final
