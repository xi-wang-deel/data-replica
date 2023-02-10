{{ config({
    "schema": "dbt_attribution",
    "tags": ["google"]
  })
}}


select
    date as day,
    location as country,
    case
        when category_name is null then 'WW_CAPT_pricing_click'
        when category_name = 'HR Analytics' then 'WW_CAPT_hr-analytics_profile-click'
        when category_name = 'Human Resources' then 'WW_CAPT_human-resources_profile_click'
        when category_name = 'Payroll' then 'WW_CAPT_payroll-pricing_click'
        when category_name = 'Workforce Management' then 'WW_CAPT_workforce-mgmt_profile_click'
        when category_name = 'Benefits Administration' then 'WW_CAPT_benefits-admin_pricing-click'
        when category_name = 'Compensation Management' then 'WW_CAPT_compensation-mgmt_pricing-click'
        when category_name = 'Onboarding' then 'WW_CAPT_onboarding_profile_click'
        when category_name = 'Entity Management' then 'WW_CAPT_entity-mgmt_profile-click'
        when category_name = 'Remote Work' then 'WW_CAPT_remote-work_profile_click'
        when category_name = 'Contractor Management' then 'WW_CAPT_contractor_pricing-click'
    end as campaign_name,
    null as campaign_id,
    'review-sites' as channel_group,
    'capterra' as channel,
    sum(clicks) as clicks,
    sum(impressions) as impressions,
    null as engagements,
    sum(conversions) as conversions,
    sum(spend) as amount_usd
from
    {{ source('funnel__nig9bo63rtl_nmjzfyy', 'capterra') }}
    {{ dbt_utils.group_by(n=6) }}