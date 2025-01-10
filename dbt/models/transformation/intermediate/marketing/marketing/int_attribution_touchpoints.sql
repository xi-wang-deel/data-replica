-- int_attribution_touchpoints.sql

{{ config(
    schema = 'marketing',
    materialized = 'table',
    tags = ['salesforce']
) }}

with prospects as (
    select
        *,
        case
            when nullif(amplitude_device_id, 'deleted') is not null and amplitude_session_id is not null
                then amplitude_session_id || ' | ' || amplitude_device_id
            else heap_id
        end as session_join_key
    from {{ ref('int_salesforce_prospects') }}
),

email_lookup as (
    select
        user_id,
        normalized_email
    from
        {{ ref('stg_deel_public__users') }}
),

marketing_programs as (
    select * from {{ ref('int_marketing_programs') }}
),

marketing_campaigns as (
    select
        *,
        -- The logic to determine if a campaign is a searchbrand campaign is unreliable due to ID-like utm_campaign.
        iff(marketing_program = 'paid_brand_search', 'paid_search', marketing_program) as marketing_program_adjusted,
        {{ dbt_utils.generate_surrogate_key(['campaign_join_key', 'utm_source', 'marketing_program_adjusted']) }} as marketing_program_adjusted_key
    from {{ ref('int_tmp_marketing_campaigns') }}
),

sf_touches as (
    select
        campaign_id as salesforce_campaign_id,
        utm_source,
        utm_medium,
        utm_campaign,
        utm_content,
        utm_term,
        utm_place,
        created_at,
        event_date,
        case when status in ('Downloaded Content', 'Downloaded') then 1 end as is_download_status,
        contact_id as contact_id,
        lead_id as lead_id,
        max(contact_id is not null) over (partition by lead_id) as has_contact
    from {{ ref('stg_salesforce_deel__campaign_members') }}
    where
        created_at >= '2023-01-01'
        and
        (utm_source != 'braze' or utm_source is null) /* filter out braze to avoid double counting of touchpoints */
),

sf_campaigns as (
    select
        campaign_id as salesforce_campaign_id,
        campaign_name,
        is_event,
        case when is_download_campaign then 1 end as downloads,
        case when is_demo_signup_campaign then 1 end as demo_signups
    from {{ ref('stg_salesforce_deel__campaigns') }}
    where
        campaign_type not in (
            'Operational',
            'Sales Prospecting',
            'Partner',
            'Partner: Tradeshow',
            'Partner Hosted Event: In Person',
            'Partner Demo Request',
            'Partner Referral Form',
            'Partner Hosted Webinar',
            'Partner Content Download'
        )
),

website_sessions as (
    select * from {{ ref('int_website_sessions') }}
),

braze_email_touchpoints as (
    select
        prospects.prospect_id,
        prospects.contact_id,
        prospects.account_id,
        null as salesforce_campaign_id,
        'braze' as touchpoint_source,
        'braze' as utm_source,
        'email-lifecycle' as utm_medium,
        email_clicks.campaign_id as utm_campaign,
        null as utm_content,
        null as utm_term,
        null as utm_place,
        null as referrer,
        null as utm_term_product,
        null as utm_term_business_unit,
        email_clicks.click_time as touched_at,
        null as salesforce_campaign_name,
        null as downloads,
        null as demo_signups
    from
        prospects
        inner join email_lookup
            on prospects.prospect_email = email_lookup.normalized_email
        inner join {{ ref('stg_braze__email_click') }} as email_clicks
            on email_lookup.user_id = email_clicks.external_user_id
        left join
            {{ ref('stg_braze__campaign_names') }} as campaign_name
            on
                email_clicks.campaign_id = campaign_name.campaign_id
    where
        not (campaign_name.campaign_name like any ('%ops%', '%partner%')) /* filter out non-lifecycle campaigns */
    group by
        all
),

braze_banner_touchpoints as (
    select
        prospects.prospect_id,
        prospects.contact_id,
        prospects.account_id,
        null as salesforce_campaign_id,
        'braze' as touchpoint_source,
        'braze' as utm_source,
        'banner-lifecycle' as utm_medium,
        banner_clicks.campaign_id as utm_campaign,
        null as utm_content,
        null as utm_term,
        null as utm_place,
        null as referrer,
        null as utm_term_product,
        null as utm_term_business_unit,
        banner_clicks.click_time as touched_at,
        null as salesforce_campaign_name,
        null as downloads,
        null as demo_signups
    from
        prospects
        inner join email_lookup
            on prospects.prospect_email = email_lookup.normalized_email
        inner join {{ ref('stg_braze__contentcard_click') }} as banner_clicks
            on email_lookup.user_id = banner_clicks.external_user_id
        left join
            {{ ref('stg_braze__campaign_names') }} as campaign_name
            on
                banner_clicks.campaign_id = campaign_name.campaign_id
    where
        not (campaign_name.campaign_name like any ('%ops%', '%partner%')) /* filter out non-lifecycle campaigns */
    group by
        all
),

website_touchpoints as (
    select
        prospects.prospect_id,
        prospects.contact_id,
        prospects.account_id,
        null as salesforce_campaign_id,
        website_sessions.session_source as touchpoint_source,
        website_sessions.utm_source,
        website_sessions.utm_medium,
        website_sessions.utm_campaign,
        website_sessions.utm_content,
        website_sessions.utm_term,
        website_sessions.utm_place,
        website_sessions.referrer,
        website_sessions.utm_term_product,
        website_sessions.utm_term_business_unit,
        website_sessions.session_started_at as touched_at,
        null as salesforce_campaign_name,
        null as downloads,
        null as demo_signups
    from
        prospects
        inner join website_sessions
            on prospects.session_join_key = website_sessions.session_join_key
),

campaign_touchpoints as (
    select
        coalesce(prospects_contacts.prospect_id, prospects_leads.prospect_id) as prospect_id,
        coalesce(prospects_contacts.contact_id, prospects_leads.contact_id) as contact_id,
        coalesce(prospects_contacts.account_id, prospects_leads.account_id) as account_id,
        sf_touches.salesforce_campaign_id,
        'salesforce' as touchpoint_source,
        sf_touches.utm_source,
        sf_touches.utm_medium,
        sf_touches.utm_campaign,
        sf_touches.utm_content,
        sf_touches.utm_term,
        sf_touches.utm_place,
        null as referrer,
        null as utm_term_product,
        null as utm_term_business_unit,
        coalesce(sf_touches.event_date, sf_touches.created_at) as touched_at,
        max(sf_campaigns.campaign_name) as salesforce_campaign_name,
        max(coalesce(sf_touches.is_download_status, sf_campaigns.downloads)) as downloads,
        max(sf_campaigns.demo_signups) as demo_signups
    from
        sf_touches
        inner join sf_campaigns
            on sf_touches.salesforce_campaign_id = sf_campaigns.salesforce_campaign_id
        left join prospects as prospects_contacts
            on
                sf_touches.contact_id is not null
                and sf_touches.contact_id = prospects_contacts.contact_id
        left join prospects as prospects_leads
            on
                sf_touches.has_contact = false
                and sf_touches.lead_id = prospects_leads.lead_id --noqa
    group by all
),

unioned as (
    select * from campaign_touchpoints
    union
    select * from website_touchpoints
    union
    select * from braze_email_touchpoints
    union
    select * from braze_banner_touchpoints
),

with_key as (
    select
        {{ dbt_utils.generate_surrogate_key([
            'prospect_id',
            'salesforce_campaign_id',
            'touchpoint_source',
            'touched_at',
            'utm_source',
            'utm_medium',
            'utm_content',
            'utm_term',
            'utm_campaign',
            'referrer'
            ]
        ) }} as touchpoint_id,
        *,
        lag(touchpoint_id) over (partition by prospect_id order by touched_at) as previous_touchpoint_id,
        -- campaign name part 6 is 'campaign details' of which part 2 is 'target'
        coalesce(split_part(split_part(utm_campaign, '_', 6), '-', 2) = 'abm', false) as is_abm_campaign,
        /* The logic to determine if a campaign is a searchbrand campaign is unreliable due to ID-like utm_campaign.
           Directly setting to false and making necessary adjustments in attribution part later.
        */
        false as is_searchbrand_type,
        {{ dbt_utils.generate_surrogate_key(['utm_medium', 'is_searchbrand_type', 'is_abm_campaign']) }} as marketing_program_unique_key
    from unioned
),

with_previous_touchpoints as (
    select
        touchpoints.* exclude (marketing_program_unique_key),
        datediff('days', previous_touchpoints.touched_at, touchpoints.touched_at) as days_since_last_touch,
        coalesce(programs.marketing_program, 'no_marketing_program_attributed') as marketing_program,
        coalesce(programs.marketing_team, 'no_marketing_team_attributed') as marketing_team,
        {{ dbt_utils.generate_surrogate_key(
            ['touchpoints.utm_campaign', 'touchpoints.utm_source', 'marketing_program']
        ) }} as marketing_program_adjusted_key
    from with_key as touchpoints
        left join with_key as previous_touchpoints
            on touchpoints.previous_touchpoint_id = previous_touchpoints.touchpoint_id
        left join marketing_programs as programs
            on touchpoints.marketing_program_unique_key = programs.unique_key
    where
        previous_touchpoints.touchpoint_id is null
        or not (
            touchpoints.touchpoint_source in ('salesforce', 'amplitude')
            and previous_touchpoints.touchpoint_source in ('salesforce', 'amplitude')
            and datediff(minutes, previous_touchpoints.touched_at, touchpoints.touched_at) between 0 and 30
        )
),


final as (
    select
        touchpoints.* exclude (marketing_program, marketing_program_adjusted_key),
        /* Get the correct marketing programs from marketing_campaigns durectly;
           particularly for 'paid_brand_search' which were all set to 'paid_search' previously
        */
        coalesce(campaigns.marketing_program, 'no_marketing_program_attributed') as marketing_program,
        coalesce(campaigns.funnel_stage, 'no_funnel_stage_attributed') as funnel_stage
    from with_previous_touchpoints as touchpoints
        left join marketing_campaigns as campaigns
            on
                touchpoints.marketing_program_adjusted_key = campaigns.marketing_program_adjusted_key
)

select * from final
