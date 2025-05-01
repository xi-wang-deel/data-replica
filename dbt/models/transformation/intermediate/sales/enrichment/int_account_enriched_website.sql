--int_account_enriched_website.sql
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['salesforce']
  )
}}

{% set vendors = ['zoominfo', 'account','duns_and_bradstreet','crunchbase','cognism','revops'] %}

with sfdc_accounts as (
    select
        a.*,
        coalesce(zi.zoominfo_api_website, a.zoominfo_sfdc_website) as zoominfo_website
    from {{ ref('stg_salesforce_deel__accounts') }} as a
        left join {{ ref('int_zoominfo_account') }} as zi
            on a.account_id = zi.account_id
),

website_clean_up as (
    select
        account_id,
        {% for vendor in vendors %} -- cleans website from https://www.deel.com/hire-employees/ to deel.com
            split_part(
                case
                    when position('//' in regexp_replace({{ vendor }}_website, 'www.', '')) > 0
                        then
                            substr(
                                regexp_replace({{ vendor }}_website, 'www.', ''),
                                position('//' in regexp_replace({{ vendor }}_website, 'www.', '')) + 2
                            )
                    else regexp_replace({{ vendor }}_website, 'www.', '')
                end,
                '/', 1
            ) as {{ vendor }}_website_clean,
        {% endfor %}

        {% for vendor in vendors %} -- cleans the website to get the domain only deel.com to deel
            split_part({{ vendor }}_website_clean, '.', 1) as {{ vendor }}_clean_domain,
        {% endfor %}

        {% for vendor in vendors %}
            coalesce(account_clean_domain = {{ vendor }}_clean_domain, false) as sfdc_{{ vendor }}_domain_match
        {% if not loop.last %},{% endif %}
        {% endfor %}

    from sfdc_accounts
)

select * from website_clean_up
