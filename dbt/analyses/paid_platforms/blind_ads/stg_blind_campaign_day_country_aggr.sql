{{ config({
    "schema": "dbt_attribution",
    "tags": ["google"]
  }) }}

select
    date_from_parts(2000 + split_part(date,'/',3), split_part(date,'/',1), split_part(date,'/',2)) as day,
    case when country = 'Curacao' then 'Curaçao'
         when country = 'South Korea' then 'Korea, Democratic People''s Republic of'
         when country = 'Taiwan' then 'Taiwan, Province of China'
         when country = 'Vietnam' then 'Viet Nam'
         else country
    end as country,
    0 as campaign_id,
    line_item as campaign_name,
    'other_paid_social' as channel_group,
    'blind_paid_ads' as channel,
    sum(ad_server_clicks) as clicks,
    sum(replace(ad_server_impressions,',','')::int) as impressions,
    sum(ad_server_cpm_and_cpc_revenue_) as amount_usd
from --raw.email.blind_reports
    {{ source('email', 'blind_reports') }}
where date != 'Total'
group by 1,2,3,4
