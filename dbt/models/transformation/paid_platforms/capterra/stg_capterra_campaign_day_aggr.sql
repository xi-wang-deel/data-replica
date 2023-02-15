{{ config({
    "schema": "dbt_attribution",
    "tags": ["google"]
  })
}}

select
    date as day,
    location as country,
    case
        when category_name is null then 'WW_CAPT_Prosp_profile'
        when category_name = 'Benefits Administration' then 'WW_CAPT_Prosp_benefits-admin'
        when category_name = 'Compensation Management' then 'WW_CAPT_Prosp_compensation-mgmt'
        when category_name = 'Contractor Management' then 'WW_CAPT_Prosp_contractor-mgmt'
        when category_name = 'Human Resources' then 'WW_CAPT_Prosp_human-resources'
        when category_name = 'Onboarding' then 'WW_CAPT_Prosp_onboarding'
        when category_name = 'Workforce Management' then 'WW_CAPT_Prosp_workforce-mgmt'
        when category_name = 'Entity Management' then 'WW_CAPT_Prosp_entity-mgmt'
        when category_name = 'HR Analytics' then 'WW_CAPT_Prosp_hr-analytics'
        when category_name = 'Payroll' then 'WW_CAPT_Prosp_payroll'
        when category_name = 'Remote Work' then 'WW_CAPT_Prosp_remote-work'
        when category_name = 'Contract Management' then 'WW_CAPT_Prosp_Contract-Mgmt'
        when category_name = 'Relocation' then 'WW_CAPT_Prosp_Relocation'
        when category_name = 'Team Management' then 'WW_CAPT_Prosp_Team-Mgmt'
        when category_name = 'Meeting' then 'WW_CAPT_Prosp_Meeting'
        when category_name = 'Attendance Tracking' then 'WW_CAPT_Prosp_Attendance-Tracking'
        when category_name = 'Employee Engagement' then 'WW_CAPT_Prosp_Employee-Engagement'
        when category_name = 'Org Chart' then 'WW_CAPT_Prosp_Org-Chart'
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