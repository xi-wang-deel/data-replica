--stg_legalpad_salesforce__contact.sql

{{
  config(
    materialized = 'view',
    schema = 'salesforce_legalpad',
    tags = ['hourly', 'legalpad']
  )
}}

with source as (
    select
    -- IDs
    ID as contact_id,
    OWNER_ID as owner_id,
    CREATED_BY_ID,
    ACCOUNT_ID,
    LAST_MODIFIED_BY_ID,
    SDR_OWNER_C,
    REFERRED_BY_C,

    -- Strings
    NAME,
    FIRST_NAME,
    LAST_NAME,
    EMAIL,
    PHONE,
    TITLE,
    TYPE_C,
    SQL_c,
    LEAD_SOURCE,
    BIRTHDATE,
    DEPARTMENT,
    DESCRIPTION,
    NO_SHOW_CP_C,
    SDR_STATUS_C,
    BIRTH_COUNTRY_C,
    JOB_TITLE_NEW_C,
    REFERRAL_LINK_C,
    HOW_CAN_WE_HELP_C,
    MEETING_TYPE_CP_C,
    ORIGINAL_SOURCE_C,
    ORIGINAL_SOURCE_DRILLDOWN_1_C,
    ORIGINAL_SOURCE_DRILLDOWN_2_C,
    TRACKING_EXPIRY_C,
    CHILIPIPER_QUEUE_C,
    EU_RESIDENT_GDPR_C,
    LINKEDIN_PROFILE_C,
    REFERRER_S_EMAIL_C,
    BOOKING_STATUS_CP_C,
    CHILIPIPER_ROUTER_C,
    TECHSTARS_PROGRAM_C,
    DISTRO_ASSIGNED_CP_C,
    ACCELERATOR_PROGRAM_C,
    LAST_DISTRO_ROUTE_CP_C,
    SPOUSE_BIRTH_COUNTRY_C,
    AMOUNT_RAISED_PICKLIST_C,
    VENTURE_BACKED_FOUNDER_C,
    CITIZENSHIP_NATIONALITY_C,
    MOST_RECENT_LP_AN_TYPE_IV_C,
    NO_COMPANY_REPRESENTATIVE_C,
    PENDING_AN_UPCOMING_EVENT_C,
    MOST_RECENT_LP_AN_TYPE_NIV_C,
    OWNS_MORE_THAN_50_OF_SHARES_C,
    HOW_DID_YOU_DISCOVER_LEGALPAD_C,
    mailing_street,
    mailing_city,
    mailing_state,
    mailing_country,

    -- Booleans
    HAS_I_485_C,
    APPROVED_EB_C,
    HAS_IV_CASE_C,
    IS_EMAIL_BOUNCED,
    I_485_APPROVED_C,
    HAS_OPTED_OUT_OF_EMAIL,
    CURRENTLY_HAS_VISA_C,

    -- Numerics
    LEAD_SCORE_C,
    AMOUNT_RAISED_C,
    SDR_LEAD_SCORE_C,

    -- Dates
    CREATED_DATE,
    LAST_VIEWED_DATE,
    SYSTEM_MODSTAMP,
    LAST_ACTIVITY_DATE,
    LAST_MODIFIED_DATE,
    MEETING_SCHEDULED_DATE_C,
    MOST_RECENT_LP_AN_DATE_IV_C,
    MOST_RECENT_LP_AN_DATE_NIV_C,
    MOST_RECENT_NIV_CASE_CREATED_C,
    SELF_REPORTED_VISA_EXPIRY_DATE_C,
    MOST_RECENT_LP_AN_EXPIRY_DATE_NIV_C

    from {{ source('salesforce_legalpad', 'contact') }}
    where
        is_deleted = FALSE
    )
select
    *
from
    source