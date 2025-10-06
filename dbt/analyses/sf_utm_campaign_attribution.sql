{{ config(
    materialized = 'table',
    schema = 'salesforce',
    tags = ['salesforce'],
    enabled = False
  )
}}

with lead_contact_base as (
    select
        email,
        created_date,
        utm_medium_c as sfdc_utm_medium,
        utm_source_c as sfdc_utm_source,
        utm_campaign_c as sfdc_utm_campaign,
        utm_content_c as sfdc_utm_content
    from --raw.salesforce.lead
        {{ source('salesforce','lead') }}
    where
        email is not null
        and is_deleted = false
        and utm_campaign_c is not null
        and utm_campaign_c not in ('website')
    union
    select
        email,
        created_date,
        utm_medium_c as sfdc_utm_medium,
        utm_source_c as sfdc_utm_source,
        utm_campaign_c as sfdc_utm_campaign,
        utm_content_c as sfdc_utm_content
    from --raw.salesforce.contact
        {{ source('salesforce','contact') }}
    where
        email is not null
        and is_deleted = false
        and utm_campaign_c is not null
        and utm_campaign_c not in ('website')
),

lead_contact_unified as (
    select
        email,
        sfdc_utm_medium,
        sfdc_utm_source,
        sfdc_utm_campaign,
        sfdc_utm_content
    from lead_contact_base
    qualify row_number() over (partition by email order by created_date desc) = 1
),

google_camp_id_name_overwrite as (
    select distinct
        campaign_id,
        last_value(campaign_name) over (partition by campaign_id order by day) as campaign_name
    from {{ ref('stg_google_campaign_day_aggr') }}
)

select
    u.email,
    u.sfdc_utm_medium,
    u.sfdc_utm_source,
    coalesce(g.campaign_name, u.sfdc_utm_campaign) as sfdc_utm_campaign,
    u.sfdc_utm_content,
    case --transition period fix
        when u.sfdc_utm_medium = 'paid-social' and u.sfdc_utm_source = 'youtube' then 'youtube'
        when u.sfdc_utm_medium = 'paid-video' and u.sfdc_utm_source = 'youtube' then 'youtube'
        when u.sfdc_utm_medium = 'native-ads' and u.sfdc_utm_source = 'yahoo-ads' then 'yahoo'
        when u.sfdc_utm_medium = 'paid-social' and u.sfdc_utm_source = 'twitter' then 'twitter_paid_ads'
        when u.sfdc_utm_medium = 'paid-company-listing' and u.sfdc_utm_source = 'trustpilot' then 'trustpilot'
        when u.sfdc_utm_medium = 'paid-social' and u.sfdc_utm_source = 'tiktok' then 'tiktok'
        when u.sfdc_utm_medium = 'native-ads' and u.sfdc_utm_source = 'taboola' then 'taboola'
        when u.sfdc_utm_medium = 'paid-company-listing' and u.sfdc_utm_source = 'sourceforge' then 'sourceforge'
        when u.sfdc_utm_medium = 'paid-listicle' and u.sfdc_utm_source = 'shortlister' then 'shortlister'
        when u.sfdc_utm_medium = 'paid-listicle' and u.sfdc_utm_source = 'selectsoftwarereviews' then 'selectsoftwarereviews'
        when u.sfdc_utm_medium = 'paid-social' and u.sfdc_utm_source = 'reddit' then 'reddit_paid_ads'
        when u.sfdc_utm_medium = 'paid-listicle' and u.sfdc_utm_source = 'recruiterslineup' then 'recruiterslineup'
        when u.sfdc_utm_medium = 'paid-social' and u.sfdc_utm_source = 'quora' then 'quora_paid_ads'
        when u.sfdc_utm_medium = 'paid-listicle' and u.sfdc_utm_source = 'peoplemanagingpeople' then 'peoplemanagingpeople'
        when u.sfdc_utm_medium = 'native-ads' and u.sfdc_utm_source = 'outbrain' then 'outbrain'
        when u.sfdc_utm_medium = 'paid-listicle' and u.sfdc_utm_source = 'natural-intelligence' then 'natural-intelligence'
        when u.sfdc_utm_medium = 'paid-listicle' and u.sfdc_utm_source = 'natural_intelligence' then 'natural_intelligence'
        when u.sfdc_utm_medium = 'paid-listicle' and u.sfdc_utm_source = 'mvf-global' then 'mvf-global'
        when u.sfdc_utm_medium = 'paid-listicle' and u.sfdc_utm_source = 'matchr' then 'matchr'
        when u.sfdc_utm_medium = 'paid-content-syndication' and u.sfdc_utm_source = 'madison-logic' then 'madison-logic'
        when u.sfdc_utm_medium = 'paid-social' and u.sfdc_utm_source = 'linkedin' then 'linkedin_paid_ads'
        when u.sfdc_utm_medium = 'paid-listicle' and u.sfdc_utm_source = 'hrlineup' then 'hrlineup'
        when u.sfdc_utm_medium = 'display' and u.sfdc_utm_source = 'google' then 'google_paid_ads'
        when u.sfdc_utm_medium = 'paid-search' and u.sfdc_utm_source = 'google' then 'google_paid_ads'
        when u.sfdc_utm_medium = 'paid-company-listing' and u.sfdc_utm_source = 'g2' then 'g2'
        when u.sfdc_utm_medium = 'paid-social' and u.sfdc_utm_source = 'facebook' then 'facebook_paid_ads'
        when u.sfdc_utm_medium = 'paid-company-listing' and u.sfdc_utm_source = 'capterra' then 'capterra'
        when u.sfdc_utm_medium = 'paid-social' and u.sfdc_utm_source = 'blind-ads' then 'blind_paid_ads'
        when u.sfdc_utm_medium = 'paid-search' and u.sfdc_utm_source = 'bing' then 'bing_paid_ads'
        when u.sfdc_utm_medium = 'sponsored-newsletter' then 'email-newsletter'

        when u.sfdc_utm_campaign rlike '[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]' then 'google_paid_ads'
        when u.sfdc_utm_campaign ilike 'search%' then 'google_paid_ads'
        when u.sfdc_utm_campaign ilike '%email-newsletter%' then 'email-newsletter'
        when u.sfdc_utm_campaign like '%^_LI^_%' escape '^' or u.sfdc_utm_campaign like '%^_LI^-%' escape '^' then 'linkedin_paid_ads'
        when u.sfdc_utm_campaign like '%^_SC^_%' escape '^' or u.sfdc_utm_campaign like '%^_SC^-%' escape '^' then 'linkedin_paid_ads'
        when u.sfdc_utm_campaign like '%^_Msg^_%' escape '^' then 'linkedin_paid_ads'
        when u.sfdc_utm_campaign like '%^_FB^_%' escape '^' then 'facebook_paid_ads'
        when u.sfdc_utm_campaign like '%^_PMP^_%' escape '^' then 'peoplemanagingpeople'
        when u.sfdc_utm_campaign in ('NAM_Prosp_Decision-Makers_INT', 'NAM_Prosp_Payroll-TTL-INT') then 'facebook_paid_ads'
        when u.sfdc_utm_campaign in ('WW_Conversations_All_RTG', 'WW_TXT_All_RTG') then 'linkedin_paid_ads'
    end as channel,
    case --transition
        when u.sfdc_utm_medium = 'paid-social' and u.sfdc_utm_source = 'youtube' then 'other_paid_social'
        when u.sfdc_utm_medium = 'paid-video' and u.sfdc_utm_source = 'youtube' then 'other_paid_social'
        when u.sfdc_utm_medium = 'native-ads' and u.sfdc_utm_source = 'yahoo-ads' then 'native'
        when u.sfdc_utm_medium = 'paid-social' and u.sfdc_utm_source = 'twitter' then 'other_paid_social'
        when u.sfdc_utm_medium = 'paid-company-listing' and u.sfdc_utm_source = 'trustpilot' then 'review-sites'
        when u.sfdc_utm_medium = 'paid-social' and u.sfdc_utm_source = 'tiktok' then 'other_paid_social'
        when u.sfdc_utm_medium = 'native-ads' and u.sfdc_utm_source = 'taboola' then 'native'
        when u.sfdc_utm_medium = 'paid-company-listing' and u.sfdc_utm_source = 'sourceforge' then 'review-sites'
        when u.sfdc_utm_medium = 'paid-listicle' and u.sfdc_utm_source = 'shortlister' then 'paid-listicle'
        when u.sfdc_utm_medium = 'paid-listicle' and u.sfdc_utm_source = 'selectsoftwarereviews' then 'paid-listicle'
        when u.sfdc_utm_medium = 'paid-social' and u.sfdc_utm_source = 'reddit' then 'other_paid_social'
        when u.sfdc_utm_medium = 'paid-listicle' and u.sfdc_utm_source = 'recruiterslineup' then 'paid-listicle'
        when u.sfdc_utm_medium = 'paid-social' and u.sfdc_utm_source = 'quora' then 'other_paid_social'
        when u.sfdc_utm_medium = 'paid-listicle' and u.sfdc_utm_source = 'peoplemanagingpeople' then 'paid-listicle'
        when u.sfdc_utm_medium = 'native-ads' and u.sfdc_utm_source = 'outbrain' then 'native'
        when u.sfdc_utm_medium = 'paid-listicle' and u.sfdc_utm_source = 'natural-intelligence' then 'paid-listicle'
        when u.sfdc_utm_medium = 'paid-listicle' and u.sfdc_utm_source = 'natural_intelligence' then 'paid-listicle'
        when u.sfdc_utm_medium = 'paid-listicle' and u.sfdc_utm_source = 'mvf-global' then 'paid-listicle'
        when u.sfdc_utm_medium = 'paid-listicle' and u.sfdc_utm_source = 'matchr' then 'paid-listicle'
        when u.sfdc_utm_medium = 'paid-content-syndication' and u.sfdc_utm_source = 'madison-logic' then 'paid-content-syndication'
        when u.sfdc_utm_medium = 'paid-social' and u.sfdc_utm_source = 'linkedin' then 'linkedin'
        when u.sfdc_utm_medium = 'paid-listicle' and u.sfdc_utm_source = 'hrlineup' then 'paid-listicle'
        when u.sfdc_utm_medium = 'display' and u.sfdc_utm_source = 'google' then 'google'
        when u.sfdc_utm_medium = 'paid-search' and u.sfdc_utm_source = 'google' then 'google'
        when u.sfdc_utm_medium = 'paid-company-listing' and u.sfdc_utm_source = 'g2' then 'review-sites'
        when u.sfdc_utm_medium = 'paid-social' and u.sfdc_utm_source = 'facebook' then 'facebook'
        when u.sfdc_utm_medium = 'paid-company-listing' and u.sfdc_utm_source = 'capterra' then 'review-sites'
        when u.sfdc_utm_medium = 'paid-social' and u.sfdc_utm_source = 'blind-ads' then 'other_paid_social'
        when u.sfdc_utm_medium = 'paid-search' and u.sfdc_utm_source = 'bing' then 'bing'
        when u.sfdc_utm_medium = 'sponsored-newsletter' then 'email-newsletter'

        when u.sfdc_utm_campaign rlike '[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]' then 'google'
        when u.sfdc_utm_campaign ilike 'search%' then 'google'
        when u.sfdc_utm_campaign ilike '%email-newsletter%' then 'email-newsletter'
        when u.sfdc_utm_campaign like '%^_LI^_%' escape '^' or u.sfdc_utm_campaign like '%^_LI^-%' escape '^' then 'linkedin'
        when u.sfdc_utm_campaign like '%^_SC^_%' escape '^' or u.sfdc_utm_campaign like '%^_SC^-%' escape '^' then 'linkedin'
        when u.sfdc_utm_campaign like '%^_Msg^_%' escape '^' then 'linkedin'
        when u.sfdc_utm_campaign like '%^_FB^_%' escape '^' then 'facebook'
        when u.sfdc_utm_campaign like '%^_PMP^_%' escape '^' then 'paid-listicle'
        when u.sfdc_utm_campaign in ('NAM_Prosp_Decision-Makers_INT', 'NAM_Prosp_Payroll-TTL-INT') then 'facebook'
        when u.sfdc_utm_campaign in ('WW_Conversations_All_RTG', 'WW_TXT_All_RTG') then 'linkedin'
    end as channel_group
from lead_contact_unified as u
    left join google_camp_id_name_overwrite as g
        on
            u.sfdc_utm_campaign = g.campaign_id::text
            and u.sfdc_utm_campaign rlike '[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'
