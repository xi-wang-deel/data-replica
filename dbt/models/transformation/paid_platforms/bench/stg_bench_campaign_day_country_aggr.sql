{{ config({
    "schema": "dbt_attribution",
    "tags": ["google"]
  }) }}

select
    iff(contains(date, '/'), date_from_parts(split_part(date,'/',3), split_part(date,'/',2), split_part(date,'/',1)),
                                date_from_parts(split_part(date,'-',1), split_part(date,'-',2), split_part(date,'-',3))) as day,
    case when message = 'HR Professionals HK' then 'Hong Kong'
         when message = 'HR Professionals SG' then 'Singapore'
         when message = 'HR Professionals AU' then 'Australia'
         when message = 'HR Professionals NZ' then 'New Zealand'
         else 'not-available'
    end as country,
    0::varchar(256) as campaign_id,
    iff(split_part(split_part(landing_page_url, 'utm_campaign=', 2), '&', 1) = '', 'not-available', split_part(split_part(landing_page_url, 'utm_campaign=', 2), '&', 1)) as campaign_name,
    case when platform = 'Yahoo DSP' then 'native'
         when platform = 'Taboola Ads' then 'native'
         when platform = 'The Trade Desk' then 'display'
         when platform = 'Meta Ads Manager' then 'facebook'
         when platform = 'LinkedIn Campaign Manager' then 'linkedin'
         else 'other_paid'
    end as channel_group,
    case when platform = 'Yahoo DSP' then 'yahoo'
         when platform = 'Taboola Ads' then 'taboola'
         when platform = 'The Trade Desk' then 'thetradedesk'
         when platform = 'Meta Ads Manager' then 'facebook_paid_ads'
         when platform = 'LinkedIn Campaign Manager' then 'linkedin_paid_ads'
         else 'bench_paid_ads'
    end as channel,
    sum(clicks) as clicks,
    sum(impressions) as impressions,
    --sum(post_engagement) as engagements,
    --sum(media_type_goal_conversions) as conversions,
    sum(cost) as amount_usd
from --raw.email.bench_reports
    {{ source('email', 'bench_reports') }}
where date is not null
    and landing_page_url is not null
group by 1,2,3,4,5,6
