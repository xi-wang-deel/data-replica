{{ config(
    schema = 'marketing',
    materialized = "table",
    enabled = false
) }}

with base_sessions as (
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
        --s.utm_campaign,
        case
            when s.utm_campaign is not null then s.utm_campaign
            when s.referrer ilike '%utm_campaign%' then split_part(split_part(s.referrer, 'utm_campaign=', 2), '&', 1)
            when s.referrer ilike '%blog%' and utm_source is null and utm_medium is null and split_part(s.referrer, '/blog/', 2) = '' then null
            when
                s.referrer ilike '%blog%' and utm_source is null and utm_medium is null
                then split_part(split_part(split_part(s.referrer, '/blog/', 2), '?', 1), '&', 1)
        end as utm_campaign,
        --s.utm_content,
        case
            when s.utm_content is not null then s.utm_content
            when s.referrer ilike '%utm_content%' then split_part(split_part(s.referrer, 'utm_content=', 2), '&', 1)
        end as utm_content,
        --s.utm_medium,
        case
            when s.utm_medium is not null then s.utm_medium
            when s.referrer ilike '%utm_medium%' then split_part(split_part(s.referrer, 'utm_medium=', 2), '&', 1)
            when s.referrer ilike '%blog%' and utm_source is null and utm_medium is null then 'content'
            when
                coalesce(landing_page_query, referrer, utm_medium, utm_source, utm_campaign, utm_content, utm_term) is null
                and landing_page = 'www.deel.com/'
                then 'organic'
            when
                coalesce(landing_page_query, utm_medium, utm_source, utm_campaign, utm_content, utm_term) is null
                and (referrer ilike '%letsdeel%' or referrer ilike '%deel%')
                and referrer not ilike '%?%'
                then 'organic'
            when
                coalesce(landing_page_query, utm_medium, utm_source, utm_campaign, utm_content, utm_term) is null
                and (referrer like '%google%' or referrer like '%bing%' or referrer like '%duckduckgo%' or referrer like '%yahoo%')
                then 'organic'
        end as utm_medium,
        --s.utm_source,
        case
            when s.utm_source is not null then s.utm_source
            when s.referrer ilike '%utm_source%' then split_part(split_part(s.referrer, 'utm_source=', 2), '&', 1)
            when s.referrer ilike '%blog%' and utm_source is null and utm_medium is null then 'organic'
            when
                coalesce(landing_page_query, referrer, utm_medium, utm_source, utm_campaign, utm_content, utm_term) is null
                and landing_page = 'www.deel.com/'
                then 'direct'
            when
                coalesce(landing_page_query, utm_medium, utm_source, utm_campaign, utm_content, utm_term) is null
                and (referrer ilike '%letsdeel%' or referrer ilike '%deel%')
                and referrer not ilike '%?%'
                then 'self-referrer'
            when
                coalesce(landing_page_query, utm_medium, utm_source, utm_campaign, utm_content, utm_term) is null
                and (referrer like '%google%' or referrer like '%bing%' or referrer like '%duckduckgo%' or referrer like '%yahoo%')
                then 'organic'
        end as utm_source,
        --s.utm_term,
        case
            when s.utm_term is not null then s.utm_term
            when s.referrer ilike '%utm_term%' then split_part(split_part(s.referrer, 'utm_term=', 2), '&', 1)
        end as utm_term,
        --s.utm_place
        case
            when landing_page_query ilike '%utm_place%' then split_part(split_part(landing_page_query, 'utm_place=', 2), '&', 1)
            when referrer ilike '%utm_place%' then split_part(split_part(referrer, 'utm_place=', 2), '&', 1)
        end as utm_place,
        case --transition period fix
            when
                (
                    utm_medium in ('paid-search', 'display')
                    or split_part(split_part(s.referrer, 'utm_medium=', 2), '&', 1) in ('paid-search', 'display')
                )
                and (utm_source = 'google' or split_part(split_part(s.referrer, 'utm_source=', 2), '&', 1) = 'google')
                then 'google_paid_ads'
            when
                (utm_medium = 'paid-search' or split_part(split_part(s.referrer, 'utm_medium=', 2), '&', 1) = 'paid-search')
                and (utm_source = 'bing' or split_part(split_part(s.referrer, 'utm_source=', 2), '&', 1) = 'bing')
                then 'bing_paid_ads'
            when utm_medium = 'paid-social' and utm_source = 'linkedin' then 'linkedin_paid_ads'
            when utm_medium = 'paid-social' and utm_source = 'facebook' then 'facebook_paid_ads'
            when
                (utm_medium = 'paid-social' or split_part(split_part(s.referrer, 'utm_medium=', 2), '&', 1) = 'paid-social')
                and (utm_source in ('youtube', 'tiktok') or split_part(split_part(s.referrer, 'utm_source=', 2), '&', 1) in ('youtube', 'tiktok'))
                then coalesce(utm_source, split_part(split_part(s.referrer, 'utm_source=', 2), '&', 1))
            when utm_medium = 'paid-social' and utm_source = 'twitter' then 'twitter_paid_ads'
            when utm_medium = 'paid-social' and utm_source = 'reddit' then 'reddit_paid_ads'
            when utm_medium = 'paid-social' and utm_source = 'quora' then 'quora_paid_ads'
            when utm_medium = 'paid-social' and utm_source = 'blind-ads' then 'blind_paid_ads'
            when utm_medium = 'paid-video' and utm_source = 'youtube' then utm_source
            when utm_medium = 'native-ads' and utm_source in ('yahoo-ads', 'taboola', 'outbrain') then utm_source
            when utm_medium = 'paid-company-listing' and utm_source in ('trustpilot', 'sourceforge', 'g2', 'capterra') then utm_source
            when utm_medium = 'article' and utm_source = 'quora' then 'quora_paid_ads'
            when utm_medium = 'article' and utm_source = 'reddit' then 'reddit_paid_ads'
            when
                (utm_medium = 'paid-listicle' or split_part(split_part(s.referrer, 'utm_medium=', 2), '&', 1) = 'paid-listicle')
                then coalesce(utm_source, split_part(split_part(s.referrer, 'utm_source=', 2), '&', 1))
            when utm_medium = 'paid-content-syndication' then utm_source
            when
                (utm_medium = 'display' or split_part(split_part(s.referrer, 'utm_medium=', 2), '&', 1) = 'display')
                then coalesce(utm_source, split_part(split_part(s.referrer, 'utm_source=', 2), '&', 1))
            when utm_medium = 'paid-lead-buy' then utm_source
            when utm_medium = 'paid-search' then coalesce(utm_source, 'other_paid')
            when utm_medium = 'sponsored-newsletter' then 'email-newsletter'
            when utm_medium = 'podcast' then utm_source

            when (utm_source like '%google%') and (utm_medium = 'cpc') then 'google_paid_ads'
            when
                (utm_source like '%facebook%' or utm_source = 'fb' or utm_source like '%instagram%' or utm_source = 'ig')
                and (utm_medium = 'cpc' or utm_medium = 'cpm' or utm_medium = 'paid')
                then 'facebook_paid_ads'
            when (utm_source like '%twitter%' or utm_source = 'tw') and (utm_medium = 'cpc' or utm_medium = 'cpm') then 'twitter_paid_ads'
            when
                (utm_source like '%linkedin%' or utm_source = 'li') and (utm_medium = 'cpc' or utm_medium = 'cpm' or utm_medium = 'paid')
                then 'linkedin_paid_ads'
            when (utm_source like '%bing%') and (utm_medium = 'cpc' or utm_medium = 'cpm') then 'bing_paid_ads'
            when (utm_source like '%reddit%') and (utm_medium = 'cpc' or utm_medium = 'cpm') then 'reddit_paid_ads'
            when (utm_source like '%quora%') and (utm_medium = 'cpc' or utm_medium = 'cpm' or utm_medium = 'article') then 'quora_paid_ads'
            when utm_source = 'blind-ads' then 'blind_paid_ads'
            when (utm_source like '%trustpilot%') and utm_medium = 'company_profile' then 'trustpilot'
            when (utm_source like '%capterra%') and utm_medium in ('company_profile', 'cpc', 'cpm') then 'capterra'
            when (utm_source like '%g2%') and utm_medium = 'company_profile' then 'g2'
            when utm_source = 'sourceforge' then 'sourceforge'
            when utm_medium = 'podcast' then 'podcast'
            when utm_source = '20vc' then '20vc'
            when utm_campaign ilike '%^_TT^_%' escape '^' then 'tiktok'
            when utm_source = 'naturalint' and utm_medium = 'cpc' then 'natural_intelligence'
            when
                utm_source = 'peoplemanagingpeople' or split_part(split_part(s.referrer, 'utm_source=', 2), '&', 1) = 'peoplemanagingpeople'
                then 'peoplemanagingpeople'
            when utm_source = 'shortlister' then 'shortlister'
            when utm_source = 'matchr' then 'matchr'
            when utm_source = 'consumervoice' then 'consumervoice'
            when
                utm_source in ('selectsoftwarereviews', 'selectsoftwarereviews.com')
                or split_part(split_part(s.referrer, 'utm_source=', 2), '&', 1) = 'selectsoftwarereviews'
                then 'selectsoftwarereviews'
            when utm_source = 'mvf-global' then 'mvf-global'
            when utm_medium = 'email-newsletter' or utm_source = 'startupbuffer.com' then 'email-newsletter'
            when utm_source = 'paved' then 'paved'
            when utm_source = 'yahoo-ads' then 'yahoo'
            when utm_source = 'taboola' then 'taboola'
            when utm_source = 'outbrain' then 'outbrain'
            when utm_source = 'madison_logic' then 'madison-logic'
            when utm_campaign = 'paid-syndication' then 'paid-content-syndication'
            when (
                utm_source not like '%google%'
                and utm_source not like '%facebook%' and utm_source != 'fb' and utm_source not like '%instagram%' and utm_source != 'ig'
                and utm_source not like '%twitter%' and utm_source != 'tw'
                and utm_source not like '%linkedin%' and utm_source != 'li'
                and utm_source not like '%bing%'
            )
            and (utm_medium = 'cpc' or utm_medium = 'ppc' or utm_medium = 'cpm' or utm_medium = 'email-newsletter' or utm_medium = 'paid')
                then 'other_paid_ads'
            when (landing_page_query like '%gclid%' or referrer like '%gclid%') then 'google_paid_ads'
            when
                (referrer like '%letsdeel.com%' or referrer like '%deel.com%')
                and referrer like '%facebook%'
                and (referrer like '%utm_medium=cpc%' or referrer like '%utm_medium=cpm%' or referrer like '%utm_medium=paid%')
                then 'facebook_paid_ads'
            when
                (referrer like '%letsdeel.com%' or referrer like '%deel.com%')
                and referrer like '%twitter%'
                and (referrer like '%utm_medium=cpc%' or referrer like '%utm_medium=cpm%')
                then 'twitter_paid_ads'
            when
                (referrer like '%letsdeel.com%' or referrer like '%deel.com%')
                and referrer like '%linkedin%'
                and (referrer like '%utm_medium=cpc%' or referrer like '%utm_medium=cpm%' or referrer like '%utm_medium=paid%')
                then 'linkedin_paid_ads'
            when
                (referrer like '%letsdeel.com%' or referrer like '%deel.com%')
                and referrer like '%quora%'
                and (referrer like '%utm_medium=cpc%' or referrer like '%utm_medium=cpm%' or referrer like '%utm_medium=article%')
                then 'quora_paid_ads'
            when
                (referrer like '%letsdeel.com%' or referrer like '%deel.com%')
                and referrer like '%reddit%'
                and (referrer like '%utm_medium=cpc%' or referrer like '%utm_medium=cpm%')
                then 'reddit_paid_ads'
            when
                (referrer like '%letsdeel.com%' or referrer like '%deel.com%')
                and referrer like '%trustpilot%'
                and referrer like '%utm_medium=company_profile%'
                then 'trustpilot'
            when
                (referrer like '%letsdeel.com%' or referrer like '%deel.com%')
                and referrer like '%capterra%'
                and (referrer like '%utm_medium=company_profile%' or referrer like '%utm_medium=cpc%' or referrer like '%utm_medium=cpm%')
                then 'capterra'
            when
                (referrer like '%letsdeel.com%' or referrer like '%deel.com%')
                and referrer like '%g2%'
                and referrer like '%utm_medium=company_profile%'
                then 'g2'
            when
                (referrer like '%letsdeel.com%' or referrer like '%deel.com%')
                and referrer like '%geekonomy%'
                and referrer like '%utm_medium=podcast%'
                then 'geekonomy'
            when
                (referrer like '%letsdeel.com%' or referrer like '%deel.com%') and referrer like '%utm_source=sendgrid.com&utm_medium=email%'
                then 'sendgrid_email'
            when
                (referrer like '%letsdeel.com%' or referrer like '%deel.com%') and referrer like '%utm_source=bing&utm_medium=cpc%'
                then 'bing_paid_ads'
            when (landing_page like '%letsdeel.com/partner%' or landing_page like '%deel.com/partner%') then 'partnerships'
            when landing_page_query like '%?source=%' then 'affiliates'
            when referrer like 'sendgrid.com' or utm_source = 'sendgrid.com' then 'sendgrid_email'
            when (
                utm_source like '%google%'
                or utm_source like '%facebook%' or utm_source = 'fb' or referrer like '%facebook%'
                or utm_source like '%instagram%' or utm_source = 'ig' or referrer like '%instagram%'
                or utm_source like '%twitter%' or utm_source = 'tw' or referrer like '%t.co%'
                or utm_source like '%linkedin%' or utm_source = 'li' or referrer like '%linkedin%'
                or utm_source like '%bing%'
            ) and (utm_medium is null or utm_medium = 'social'
            ) then 'organic_social'
            when (utm_source = 'deel_blog' and utm_medium = 'banner') then 'blog_banners'
            when
                (
                    referrer like '%google%'
                    or referrer like '%bing%'
                    or referrer like '%duckduckgo%'
                    or referrer like '%yahoo%'
                    or utm_source like '%google%'
                )
                and (landing_page like '%tutorials%' or landing_page like '%blog%' or landing_page ilike '%resources%')
                then 'organic_content'
            when utm_source in ('google.com', 'bing.com', 'duckduckgo.com') and utm_medium = 'organic' then 'organic_search'
            when
                (
                    referrer like '%google%'
                    or referrer like '%bing%'
                    or referrer like '%duckduckgo%'
                    or referrer like '%yahoo%'
                    or utm_source like '%google%'
                )
                and (landing_page not like '%tutorials%' and landing_page not like '%blog%' or landing_page not ilike '%resources%')
                then 'organic_core'
            when utm_campaign like '%DIS%' or utm_campaign like '%Display%' then 'display'
            when referrer ilike '%deel.training%' or referrer ilike '%dev.deel%' or referrer ilike '%deel.team%' then 'internal_deel_testing'
            when s.referrer ilike '%blog%' and utm_source is null and utm_medium is null then 'blog_content'
            when
                utm_medium = 'referral'
                and (
                    utm_source in ('linkedin.com', 'linktr.ee')
                    or split_part(split_part(s.referrer, 'utm_campaign=', 2), '&', 1) = 'FB_Profile-Button'
                )
                then 'organic_social'
            when
                coalesce(landing_page_query, referrer, utm_medium, utm_source, utm_campaign, utm_content, utm_term, utm_place) is null
                and landing_page = 'www.deel.com/'
                then 'direct'
            when
                coalesce(landing_page_query, utm_medium, utm_source, utm_campaign, utm_content, utm_term, utm_place) is null
                and (referrer ilike '%letsdeel%' or referrer ilike '%deel%')
                and referrer not ilike '%?%'
                then 'self-referrer'
            when coalesce(landing_page_query, referrer, utm_medium, utm_source, utm_campaign, utm_content, utm_term, utm_place) is null then 'other'
            else 'long_tail'
        end as channel,
        case --transition period fix
            when
                (
                    utm_medium in ('paid-search', 'display')
                    or split_part(split_part(s.referrer, 'utm_medium=', 2), '&', 1) in ('paid-search', 'display')
                )
                and (utm_source = 'google' or split_part(split_part(s.referrer, 'utm_source=', 2), '&', 1) = 'google')
                then 'google'
            when
                (utm_medium = 'paid-search' or split_part(split_part(s.referrer, 'utm_medium=', 2), '&', 1) = 'paid-search')
                and (utm_source = 'bing' or split_part(split_part(s.referrer, 'utm_source=', 2), '&', 1) = 'bing')
                then 'bing'
            when utm_medium = 'paid-social' and utm_source = 'linkedin' then 'linkedin'
            when utm_medium = 'paid-social' and utm_source = 'facebook' then 'facebook'
            when
                (utm_medium = 'paid-social' or split_part(split_part(s.referrer, 'utm_medium=', 2), '&', 1) = 'paid-social')
                and (
                    utm_source in ('quora', 'reddit', 'twitter', 'youtube', 'blind-ads', 'tiktok')
                    or split_part(split_part(s.referrer, 'utm_source=', 2), '&', 1) in (
                        'quora', 'reddit', 'twitter', 'youtube', 'blind-ads', 'tiktok'
                    )
                )
                then 'other_paid_social'
            when utm_medium = 'paid-video' and utm_source = 'youtube' then 'other_paid_social'
            when utm_medium = 'native-ads' and utm_source in ('yahoo-ads', 'taboola', 'outbrain') then 'native'
            when utm_medium = 'paid-company-listing' and utm_source in ('trustpilot', 'sourceforge', 'g2', 'capterra') then 'review-sites'
            when utm_medium = 'article' then 'other_paid_social'
            when (utm_medium = 'paid-listicle' or split_part(split_part(s.referrer, 'utm_medium=', 2), '&', 1) = 'paid-listicle') then 'paid-listicle'
            when utm_medium = 'paid-content-syndication' then 'paid-content-syndication'
            when (utm_medium = 'display' or split_part(split_part(s.referrer, 'utm_medium=', 2), '&', 1) = 'display') then 'other_paid'
            when utm_medium = 'paid-lead-buy' then 'other_paid'
            when utm_medium = 'paid-search' then 'other_paid'
            when utm_medium = 'sponsored-newsletter' then 'email-newsletter'
            when utm_medium = 'podcast' then 'other_paid'

            when (utm_source like '%google%') and (utm_medium = 'cpc') then 'google'
            when
                (utm_source like '%facebook%' or utm_source = 'fb' or utm_source like '%instagram%' or utm_source = 'ig')
                and (utm_medium = 'cpc' or utm_medium = 'cpm' or utm_medium = 'paid')
                then 'facebook'
            when (utm_source like '%twitter%' or utm_source = 'tw') and (utm_medium = 'cpc' or utm_medium = 'cpm') then 'other_paid_social'
            when
                (utm_source like '%linkedin%' or utm_source = 'li') and (utm_medium = 'cpc' or utm_medium = 'cpm' or utm_medium = 'paid')
                then 'linkedin'
            when (utm_source like '%bing%') and (utm_medium = 'cpc' or utm_medium = 'cpm') then 'bing'
            when (utm_source like '%reddit%') and (utm_medium = 'cpc' or utm_medium = 'cpm') then 'other_paid_social'
            when (utm_source like '%quora%') and (utm_medium = 'cpc' or utm_medium = 'cpm' or utm_medium = 'article') then 'other_paid_social'
            when utm_source = 'blind-ads' then 'other_paid_social'
            when (utm_source like '%trustpilot%') and utm_medium = 'company_profile' then 'review-sites'
            when (utm_source like '%capterra%') and utm_medium in ('company_profile', 'cpc', 'cpm') then 'review-sites'
            when (utm_source like '%g2%') and utm_medium = 'company_profile' then 'review-sites'
            when utm_source = 'sourceforge' then 'review-sites'
            when utm_medium = 'podcast' then 'podcast'
            when utm_source = '20vc' then 'podcast'
            when utm_campaign ilike '%^_TT^_%' escape '^' then 'other_paid_social'
            when utm_source = 'naturalint' and utm_medium = 'cpc' then 'paid-listicle'
            when
                (utm_source = 'peoplemanagingpeople' and utm_medium = 'display')
                or (split_part(split_part(s.referrer, 'utm_source=', 2), '&', 1) = 'peoplemanagingpeople' and utm_medium = 'display')
                then 'other_paid'
            when
                utm_source = 'peoplemanagingpeople' or split_part(split_part(s.referrer, 'utm_source=', 2), '&', 1) = 'peoplemanagingpeople'
                then 'paid-listicle'
            when utm_source = 'shortlister' then 'paid-listicle'
            when utm_source = 'matchr' then 'paid-listicle'
            when utm_source = 'consumervoice' then 'paid-listicle'
            when
                utm_source in ('selectsoftwarereviews', 'selectsoftwarereviews.com')
                or split_part(split_part(s.referrer, 'utm_source=', 2), '&', 1) = 'selectsoftwarereviews'
                then 'paid-listicle'
            when utm_source = 'mvf-global' then 'paid-listicle'
            when utm_medium = 'email-newsletter' or utm_source = 'startupbuffer.com' then 'email-newsletter'
            when utm_source = 'paved' then 'email-newsletter'
            when utm_source = 'yahoo-ads' then 'native'
            when utm_source = 'taboola' then 'native'
            when utm_source = 'outbrain' then 'native'
            when utm_source = 'madison_logic' then 'paid-content-syndication'
            when utm_campaign = 'paid-syndication' then 'paid-content-syndication'
            when (
                utm_source not like '%google%'
                and utm_source not like '%facebook%' and utm_source != 'fb' and utm_source not like '%instagram%' and utm_source != 'ig'
                and utm_source not like '%twitter%' and utm_source != 'tw'
                and utm_source not like '%linkedin%' and utm_source != 'li'
                and utm_source not like '%bing%'
            )
            and (utm_medium = 'cpc' or utm_medium = 'ppc' or utm_medium = 'cpm' or utm_medium = 'email-newsletter' or utm_medium = 'paid')
                then 'other_paid'
            when (landing_page_query like '%gclid%' or referrer like '%gclid%') then 'google'
            when
                (referrer like '%letsdeel.com%' or referrer like '%deel.com%')
                and referrer like '%facebook%'
                and (referrer like '%utm_medium=cpc%' or referrer like '%utm_medium=cpm%' or referrer like '%utm_medium=paid%')
                then 'facebook'
            when
                (referrer like '%letsdeel.com%' or referrer like '%deel.com%')
                and referrer like '%twitter%'
                and (referrer like '%utm_medium=cpc%' or referrer like '%utm_medium=cpm%')
                then 'other_paid_social'
            when
                (referrer like '%letsdeel.com%' or referrer like '%deel.com%')
                and referrer like '%linkedin%'
                and (referrer like '%utm_medium=cpc%' or referrer like '%utm_medium=cpm%' or referrer like '%utm_medium=paid%')
                then 'linkedin'
            when
                (referrer like '%letsdeel.com%' or referrer like '%deel.com%')
                and referrer like '%quora%'
                and (referrer like '%utm_medium=cpc%' or referrer like '%utm_medium=cpm%' or referrer like '%utm_medium=article%')
                then 'other_paid_social'
            when
                (referrer like '%letsdeel.com%' or referrer like '%deel.com%')
                and referrer like '%reddit%'
                and (referrer like '%utm_medium=cpc%' or referrer like '%utm_medium=cpm%')
                then 'other_paid_social'
            when
                (referrer like '%letsdeel.com%' or referrer like '%deel.com%')
                and referrer like '%trustpilot%'
                and referrer like '%utm_medium=company_profile%'
                then 'review-sites'
            when
                (referrer like '%letsdeel.com%' or referrer like '%deel.com%')
                and referrer like '%capterra%'
                and (referrer like '%utm_medium=company_profile%' or referrer like '%utm_medium=cpc%' or referrer like '%utm_medium=cpm%')
                then 'review-sites'
            when
                (referrer like '%letsdeel.com%' or referrer like '%deel.com%')
                and referrer like '%g2%'
                and referrer like '%utm_medium=company_profile%'
                then 'review-sites'
            when
                (referrer like '%letsdeel.com%' or referrer like '%deel.com%')
                and referrer like '%geekonomy%'
                and referrer like '%utm_medium=podcast%'
                then 'podcast'
            when
                (referrer like '%letsdeel.com%' or referrer like '%deel.com%') and referrer like '%utm_source=sendgrid.com&utm_medium=email%'
                then 'nonpaid'
            when (referrer like '%letsdeel.com%' or referrer like '%deel.com%') and referrer like '%utm_source=bing&utm_medium=cpc%' then 'bing'
            when (landing_page like '%letsdeel.com/partner%' or landing_page like '%deel.com/partner%') then 'nonpaid'
            when landing_page_query like '%?source=%' then 'nonpaid'
            when referrer like 'sendgrid.com' or utm_source = 'sendgrid.com' then 'nonpaid'
            when (
                utm_source like '%google%'
                or utm_source like '%facebook%' or utm_source = 'fb' or referrer like '%facebook%'
                or utm_source like '%instagram%' or utm_source = 'ig' or referrer like '%instagram%'
                or utm_source like '%twitter%' or utm_source = 'tw' or referrer like '%t.co%'
                or utm_source like '%linkedin%' or utm_source = 'li' or referrer like '%linkedin%'
                or utm_source like '%bing%'
            ) and (utm_medium is null or utm_medium = 'social'
            ) then 'organic'
            when (utm_source = 'deel_blog' and utm_medium = 'banner') then 'nonpaid'
            when
                (
                    referrer like '%google%'
                    or referrer like '%bing%'
                    or referrer like '%duckduckgo%'
                    or referrer like '%yahoo%'
                    or utm_source like '%google%'
                )
                and (landing_page like '%tutorials%' or landing_page like '%blog%' or landing_page ilike '%resources%')
                then 'organic'
            when utm_source in ('google.com', 'bing.com', 'duckduckgo.com') and utm_medium = 'organic' then 'organic'
            when
                (
                    referrer like '%google%'
                    or referrer like '%bing%'
                    or referrer like '%duckduckgo%'
                    or referrer like '%yahoo%'
                    or utm_source like '%google%'
                )
                and (landing_page not like '%tutorials%' and landing_page not like '%blog%' or landing_page not ilike '%resources%')
                then 'organic'
            when utm_campaign like '%DIS%' or utm_campaign like '%Display%' then 'display'
            when referrer ilike '%deel.training%' or referrer ilike '%dev.deel%' or referrer ilike '%deel.team%' then 'internal_deel_testing'
            when s.referrer ilike '%blog%' and utm_source is null and utm_medium is null then 'organic'
            when
                utm_medium = 'referral'
                and (
                    utm_source in ('linkedin.com', 'linktr.ee')
                    or split_part(split_part(s.referrer, 'utm_campaign=', 2), '&', 1) = 'FB_Profile-Button'
                )
                then 'organic'
            when
                coalesce(landing_page_query, referrer, utm_medium, utm_source, utm_campaign, utm_content, utm_term, utm_place) is null
                and landing_page = 'www.deel.com/'
                then 'organic'
            when
                coalesce(landing_page_query, utm_medium, utm_source, utm_campaign, utm_content, utm_term, utm_place) is null
                and (referrer ilike '%letsdeel%' or referrer ilike '%deel%')
                and referrer not ilike '%?%'
                then 'organic'
            when coalesce(landing_page_query, referrer, utm_medium, utm_source, utm_campaign, utm_content, utm_term, utm_place) is null then 'other'
            else 'nonpaid'
        end as channel_group
    from {{ source('heap','sessions') }} as s
    where
        landing_page like '%deel%' --only care about main page
        and split_part(landing_page, '.', 1) not in ('demo', 'app', 'microverse') --excluding test and misc visits
)

select * from base_sessions
