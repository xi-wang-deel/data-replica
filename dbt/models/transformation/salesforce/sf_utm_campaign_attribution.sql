{{ config(
    materialized = 'table',
    schema = 'salesforce',
    tags = ['salesforce']
  )
}}

with lead_contact_base as (
    select
        email,
        created_date,
        utm_campaign_c as sfdc_utm_campaign,
        utm_content_c as sfdc_utm_content
    from --raw.salesforce.lead
        {{ source('salesforce','lead') }}
    where email is not null
        and is_deleted = false
        and utm_campaign_c is not null
        and utm_campaign_c not in ('website')
    union
    select
        email,
        created_date,
        utm_campaign_c as sfdc_utm_campaign,
        utm_content_c as sfdc_utm_content
    from --raw.salesforce.contact
        {{ source('salesforce','contact') }}
    where email is not null
        and is_deleted = false
        and utm_campaign_c is not null
        and utm_campaign_c not in ('website')
),

lead_contact_unified as (
    select
        email,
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
    coalesce(g.campaign_name, u.sfdc_utm_campaign) as sfdc_utm_campaign,
    u.sfdc_utm_content,
    case when u.sfdc_utm_campaign rlike '[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]' then 'google_paid_ads'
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
    case when u.sfdc_utm_campaign rlike '[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]' then 'google'
         when u.sfdc_utm_campaign ilike 'search%' then 'google'
         when u.sfdc_utm_campaign ilike '%email-newsletter%' then 'email-newsletter'
         when u.sfdc_utm_campaign like '%^_LI^_%' escape '^' or u.sfdc_utm_campaign like '%^_LI^-%' escape '^' then 'linkedin'
         when u.sfdc_utm_campaign like '%^_SC^_%' escape '^' or u.sfdc_utm_campaign like '%^_SC^-%' escape '^' then 'linkedin'
         when u.sfdc_utm_campaign like '%^_Msg^_%' escape '^' then 'linkedin'
         when u.sfdc_utm_campaign like '%^_FB^_%' escape '^' then 'facebook'
         when u.sfdc_utm_campaign like '%^_PMP^_%' escape '^' then 'paid-listicles'
         when u.sfdc_utm_campaign in ('NAM_Prosp_Decision-Makers_INT', 'NAM_Prosp_Payroll-TTL-INT') then 'facebook'
         when u.sfdc_utm_campaign in ('WW_Conversations_All_RTG', 'WW_TXT_All_RTG') then 'linkedin'
    end as channel_group
from lead_contact_unified u
left join google_camp_id_name_overwrite g
    on u.sfdc_utm_campaign = g.campaign_id::text
    and u.sfdc_utm_campaign rlike '[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'
