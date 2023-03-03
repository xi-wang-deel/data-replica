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
        c.contact_id,
        c.owner_id,
        c.created_by_id,
        c.account_id,
        c.last_modified_by_id,
        c.sdr_owner,
        c.referred_by,

        -- strings
        c.name,
        c.first_name,
        c.last_name,
        c.email,
        c.phone,
        c.title,
        c.type,
        c.sql,
        c.lead_source,
        c.birthdate,
        c.department,
        c.description,
        c.no_show_cp,
        c.sdr_status,
        c.birth_country,
        c.job_title,
        c.referral_link,
        c.how_can_we_help,
        c.meeting_type_cp,
        c.original_source,
        c.original_source_drilldown_1,
        c.original_source_drilldown_2,
        c.tracking_expiry,
        c.chilipiper_queue,
        c.eu_resident_gdpr,
        c.linkedin_profile,
        c.referrer_s_email,
        c.booking_status_cp,
        c.chilipiper_router,
        c.techstars_program,
        c.distro_assigned_cp,
        c.accelerator_program,
        c.last_distro_route_cp,
        c.spouse_birth_country,
        c.amount_raised_picklist,
        c.venture_backed_founder,
        c.citizenship_nationality,
        c.most_recent_lp_an_type_iv,
        c.no_company_representative,
        c.pending_an_upcoming_event,
        c.most_recent_lp_an_type_niv,
        c.owns_more_than_50_of_shares,
        c.how_did_you_discover_legalpad,
        c.mailing_street,
        c.mailing_city,
        c.mailing_state,
        c.mailing_country,

        -- booleans
        c.has_i_485,
        c.approved_eb,
        c.has_iv_case,
        c.is_email_bounced,
        c.i_485_approved,
        c.has_opted_out_of_email,
        c.currently_has_visa,

        -- numerics
        c.lead_score,
        c.amount_raised,
        c.sdr_lead_score,

        -- dates
        c.created_date,
        c.last_viewed_date,
        c.system_modstamp,
        c.last_activity_date,
        c.last_modified_date,
        c.meeting_scheduled_date,
        c.most_recent_lp_an_date_iv,
        c.most_recent_lp_an_date_niv,
        c.most_recent_niv_case_created,
        c.self_reported_visa_expiry_date,
        c.most_recent_lp_an_expiry_date_niv
    from
        {{ ref("stg_salesforce_legalpad__contact") }} as c
)

select *
from final
