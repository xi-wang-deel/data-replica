{{config({
    "schema": "heap",
    "tags": ["attribution_model"]
  })
}}

WITH base_sessions as (
select
    s.session_id as heap_session_id,
    s.user_id as heap_user_id,
    s.time as heap_session_time,
    s.browser,
    s.city,
    s.region,
    s.country,
    s.device_type,
    s.landing_page,
    s.landing_page_query,
    s.library,
    s.platform,
    s.referrer,
    s.utm_campaign,
    s.utm_content,
    s.utm_medium,
    s.utm_source,
    s.utm_term,
    case
        when (utm_source like '%google%') and (utm_medium = 'cpc') then 'google_paid_ads'
        when (utm_source like '%twitter%' or utm_source = 'tw') and (utm_medium = 'social') then 'organic_twitter'
        when (utm_source like '%facebook%' or utm_source = 'fb' or utm_source like '%instagram%' or utm_source = 'ig') and (utm_medium = 'cpc' or utm_medium = 'cpm') then 'facebook_paid_ads'
        when (utm_source like '%twitter%' or utm_source = 'tw') and (utm_medium = 'cpc' or utm_medium = 'cpm') then 'twitter_paid_ads'
        when (utm_source like '%linkedin%' or utm_source = 'li') and (utm_medium = 'cpc' or utm_medium = 'cpm') then 'linkedin_paid_ads'
        when (utm_source like '%bing%') and (utm_medium = 'cpc' or utm_medium = 'cpm') then 'bing_paid_ads'
        when (utm_source like '%reddit%') and (utm_medium = 'cpc' or utm_medium = 'cpm') then 'reddit_paid_ads'
        when (utm_source like '%quora%') and (utm_medium = 'cpc' or utm_medium = 'cpm' or utm_medium = 'article') then 'quora_paid_ads'
        when (utm_source like '%trustpilot%') and utm_medium = 'company_profile' then 'trustpilot'
        when (utm_source like '%capterra%') and utm_medium = 'company_profile' then 'capterra'
        when (utm_source like '%g2%') and utm_medium = 'company_profile' then 'g2'
        when (utm_source like '%geekonomy%') and utm_medium = 'podcast' then 'geekonomy'
        when (utm_source not like '%google%'
                and utm_source not like '%facebook%' and utm_source <> 'fb' and utm_source not like '%instagram%' and utm_source <> 'ig'
                and utm_source not like '%twitter%' and utm_source <> 'tw'
                and utm_source not like '%linkedin%' and utm_source <> 'li'
                and utm_source not like '%bing%')
                and (utm_medium = 'cpc' or utm_medium = 'cpm' or utm_medium = 'email-newsletter') then 'other_paid_ads'
        when (landing_page_query LIKE '%gclid%' OR referrer LIKE '%gclid%') then 'google_paid_ads'
        when referrer LIKE '%letsdeel%' AND referrer LIKE '%facebook%' and (referrer LIKE '%utm_medium=cpc%' OR referrer LIKE '%utm_medium=cpm%') then 'facebook_paid_ads'
        when referrer LIKE '%letsdeel%' AND referrer LIKE '%twitter%' and (referrer LIKE '%utm_medium=cpc%' OR referrer LIKE '%utm_medium=cpm%') then 'twitter_paid_ads'
        when referrer LIKE '%letsdeel%' AND referrer LIKE '%linkedin%' and (referrer LIKE '%utm_medium=cpc%' OR referrer LIKE '%utm_medium=cpm%') then 'linkedin_paid_ads'
        when referrer LIKE '%letsdeel%' AND referrer LIKE '%quora%' and (referrer LIKE '%utm_medium=cpc%' OR referrer LIKE '%utm_medium=cpm%' OR referrer LIKE '%utm_medium=article%') then 'quora_paid_ads'
        when referrer LIKE '%letsdeel%' AND referrer LIKE '%reddit%' and (referrer LIKE '%utm_medium=cpc%' OR referrer LIKE '%utm_medium=cpm%') then 'reddit_paid_ads'
        when referrer LIKE '%letsdeel%' AND referrer LIKE '%trustpilot%' and referrer LIKE '%utm_medium=company_profile%' then 'trustpilot'
        when referrer LIKE '%letsdeel%' AND referrer LIKE '%capterra%' and referrer LIKE '%utm_medium=company_profile%' then 'capterra'
        when referrer LIKE '%letsdeel%' AND referrer LIKE '%g2%' and referrer LIKE '%utm_medium=company_profile%' then 'g2'
        when referrer LIKE '%letsdeel%' AND referrer LIKE '%geekonomy%' and referrer LIKE '%utm_medium=podcast%' then 'geekonomy'
        when referrer LIKE '%letsdeel%' AND referrer LIKE '%utm_source=sendgrid.com&utm_medium=email%' then 'email'
        when referrer LIKE '%letsdeel%' AND referrer LIKE '%utm_source=bing&utm_medium=cpc%' then 'bing_paid_ads'
        when landing_page like '%letsdeel.com/partner%' then 'partnerships'
        when landing_page_query like '%?source=%' then 'affiliates'
        when referrer like 'sendgrid.com' then 'sendgrid_email'
        when (utm_source like '%google%'
            or utm_source like '%facebook%' or utm_source = 'fb' or referrer like '%facebook%'
            or utm_source like '%instagram%' or utm_source = 'ig' or referrer like '%instagram%'
            or utm_source like '%twitter%' or utm_source = 'tw'  or referrer like '%t.co%'
            or utm_source like '%linkedin%' or utm_source = 'li' or referrer like '%linkedin%'
            or utm_source  like '%bing%') and (utm_medium is null) then 'organic_social'
        when (utm_source = 'deel_blog' and utm_medium = 'banner') then 'blog_banners'
        when (referrer like '%google%' or referrer like '%bing%' or referrer like '%duckduckgo%' or referrer like '%yahoo%' or utm_source like '%google%') and (landing_page like '%tutorials%' or landing_page like '%blog%' or landing_page ilike '%deel-resources%') then 'organic_content'
        when (referrer like '%google%' or referrer like '%bing%' or referrer like '%duckduckgo%' or referrer like '%yahoo%' or utm_source like '%google%') and (landing_page not like '%tutorials%' and landing_page not like '%blog%' or landing_page not ilike '%deel-resources%') then 'organic_core'
        WHEN (referrer IS NULL AND landing_page_query IS NULL) OR (referrer ILIKE '%letsdeel%' AND landing_page_query IS NULL) THEN 'other'
        else 'long_tail'
    end as channel
from {{source('heap','sessions')}} s
where landing_page like '%letsdeel%' --only care about main page
and split_part(landing_page, '.', 1) not in ('demo', 'app', 'microverse') --excluding test and misc visits
)

SELECT *
FROM base_sessions