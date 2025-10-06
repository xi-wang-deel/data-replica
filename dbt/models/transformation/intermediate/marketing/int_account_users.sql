-- int_account_users

{{ config(
    schema = 'marketing',
    materialized = 'table',
    tags = ['salesforce']
) }}

with leads as (
    select * from {{ ref('stg_salesforce_deel__leads') }}
),

contacts as (
    select * from {{ ref('stg_salesforce_deel__contacts') }}
),

accounts as (
    select * from {{ ref('stg_salesforce_deel__accounts') }}
),

users as (
    select * from {{ ref('stg_salesforce_deel__users') }}
),

deel_profiles as (
    select * from {{ ref('stg_deel_public__profile') }}
),

email_domain_exclusion_list as (
    select * from {{ ref('account_users_email_domain_exclusion_list') }}
),

profile_users as (
    select
        email,
        last_organization_id as organization_id,
        user_id as deel_user_id,
        profile_id as deel_client_profile_id
    from deel_profiles
    where
        profile_type = 'client'
        and last_organization_id is not null
    qualify row_number() over (partition by email, last_organization_id order by created_at asc) = 1
),

contact_users as (  -- One row for each lead + contact combination. Note that this is a 1:many join; multiple leads can
    -- be connected to the same contact on Salesforce and in this case this model should include all of them. If a lead exist,
    -- this should be used for the final surrogate key below
    select
        -- IDs
        contacts.contact_id,
        leads.lead_id,
        coalesce(leads.lead_id, contacts.contact_id) as lead_contact_id,
        contacts.account_id,
        accounts.organization_id,
        contacts.hubspot_id,
        nullif(contacts.amplitude_device_id, '') as amplitude_device_id,
        nullif(contacts.amplitude_session_id, '') as amplitude_session_id,
        profile_users.deel_user_id,
        profile_users.deel_client_profile_id,
        contacts.owner_id,
        contacts.contact_sdr_owner_id as sdr_owner_id,

        -- Strings
        contacts.email as account_user_email,
        contacts.email_domain as account_user_email_domain,
        contacts.first_name as account_user_first_name,
        contacts.last_name as account_user_last_name,
        contacts.phone as account_user_phone_number,
        contacts.status as account_user_status,
        contacts.partner_lead_source,
        contacts.utm_source,
        contacts.utm_medium,
        contacts.utm_campaign,
        contacts.utm_content,
        contacts.utm_term,
        contacts.utm_place,
        contacts.linkedin_url,
        contacts.never_bounce_status,

        -- Timestamps
        leads.lead_created_at,
        contacts.contact_created_at,
        contacts.never_bounce_verified_at

    from
        contacts
        left join leads
            on contacts.contact_id = leads.contact_id
        left join accounts
            on contacts.account_id = accounts.account_id
        left join profile_users
            on
                contacts.email = profile_users.email
                and accounts.organization_id = profile_users.organization_id
),

lead_users as ( -- Extract only leads with no converted contact - these will not be included in the contact_users CTE above
    select
        -- IDs
        null as contact_id,
        lead_id,
        lead_id as lead_contact_id,
        null as account_id,
        null as organization_id,
        hubspot_id,
        nullif(amplitude_device_id, '') as amplitude_device_id,
        nullif(amplitude_session_id, '') as amplitude_session_id,
        null as deel_user_id,
        null as deel_client_profile_id,
        owner_id,
        lead_sdr_owner_id as sdr_owner_id,

        -- Strings
        email as account_user_email,
        email_domain as account_user_email_domain,
        first_name as account_user_first_name,
        last_name as account_user_last_name,
        phone as account_user_phone_number,
        status as account_user_status,
        partner_lead_source,
        utm_source,
        utm_medium,
        utm_campaign,
        utm_content,
        utm_term,
        utm_place,
        linkedin_url,
        never_bounce_status,

        -- Timestamps
        lead_created_at,
        null as contact_created_at,
        never_bounce_verified_at

    from leads
    where
        contact_id is null
        -- there are lead with contact_id NULL but is_converted flagged, these are not available in Salesforce app anymore
        and is_converted = false
),

unioned as (
    select * from contact_users
    union all
    select * from lead_users
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['lead_contact_id']) }} as account_user_id,
        u.*,
        iff(
            u.amplitude_device_id is not null and u.amplitude_session_id is not null,
            u.amplitude_session_id || ' | ' || u.amplitude_device_id,
            null
        ) as account_user_session_join_key,
        least_ignore_nulls(u.contact_created_at, u.lead_created_at) as account_user_created_at,
        coalesce(el.domain is not null, false) as has_excluded_email_domain,
        coalesce(el.is_personal, false) as is_personal_email,
        sdr.name as sdr_owner_name
    from unioned as u
        left join email_domain_exclusion_list as el
            on u.account_user_email_domain = el.domain

        left join users as sdr
            on u.sdr_owner_id = sdr.user_id
)

select * from final
