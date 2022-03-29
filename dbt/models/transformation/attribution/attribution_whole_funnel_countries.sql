{{ config({
    "schema": "attribution",
    "tags": ["attribution_model"],
    "materialized": "table",
  }) }}

with unioned as (
    select
        date_trunc('day',period::timestamp) as period,
        country,
        channel,
        campaign,
        sum(weight) as occurences,
        'attribution_uniques' as category
    from {{ ref('attribution_uniques') }}
    group by 1,2,3,4
    union all
    select
        date_trunc('day',period::timestamp) as period,
        country,
        channel,
        campaign,
        sum(weight) as occurences,
        'attribution_demo_booked' as category
    from {{ ref('attribution_demo_booked') }}
    group by 1,2,3,4
    union all
    select
        date_trunc('day',period::timestamp) as period,
        country,
        channel,
        campaign,
        sum(weight) as occurences,
        'attribution_demo_completed' as category
    from {{ ref('attribution_demo_completed') }}
    group by 1,2,3,4
    union all
    select
        date_trunc('day',period::timestamp) as period,
        country,
        channel,
        campaign,
        sum(weight) as occurences,
        'attribution_sqo' as category
    from {{ ref('attribution_sqo') }}
    group by 1,2,3,4
    union all
    select
        date_trunc('day',period::timestamp) as period,
        country,
        channel,
        campaign,
        sum(weight) as occurences,
        'attribution_closed_won' as category
    from {{ ref('attribution_closed') }}
    group by 1,2,3,4
)

    select
        period,
        country,
        channel,
        case
            when campaign = 'APAC-T1_Prosp_SC_GRP-FNC_Sml' then 'APAC-T1_Prosp_SC_HR-GRP-FNC_Sml'
            when campaign = 'EMEA-T1_Prosp_SC_GRP-FNC_Lrg' then 'EMEA-T1_Prosp_SC_HR-GRP-FNC_Lrg'
            when campaign = 'EMEA-T1_Prosp_SC_GRP-FNC_Med' then 'EMEA-T1_Prosp_SC_HR-GRP-FNC_Med'
            when campaign = 'EMEA-T1_Prosp_SC_GRP-FNC_Mid' then 'EMEA-T1_Prosp_SC_HR-GRP-FNC_Mid'
            when campaign = 'EMEA-T1_Prosp_SC_GRP-FNC_Sml' then 'EMEA-T1_Prosp_SC_HR-GRP-FNC_Sml'
            when campaign = 'EMEA-T1_Prosp_TXT_HR-GRP-FNC_Sml' then 'EMEA-T1_Prosp_TXT_HR-GRP-SNR_Sml'
            when campaign = 'WW_CAPT_payroll-profile_click' then 'WW_CAPT_payroll'
            when campaign = 'WW_CAPT_human-resources_profile_click' then 'WW_CAPT_human-resources'
            when campaign = 'WW_CAPT_workforce-mgmt_profile_click' then 'WW_CAPT_workforce-mgmt'
            when campaign = 'WW_CAPT_remote-work_profile_click' then 'WW_CAPT_remote-work'
            when campaign = 'WW_CAPT_onboarding_profile-click' then 'WW_CAPT_onboarding'
            when campaign = 'WW_CAPT_contractor-mgmt_profile-click' then 'WW_CAPT_contractor-mgmt'
            when campaign = 'WW_CAPT_compensation-mgmt_profile-click' then 'WW_CAPT_compensation-mgmt'
            when campaign = 'WW_CAPT_hr-analytics_profile-click' then 'WW_CAPT_hr-analytics'
            when campaign = 'WW_CAPT_benefits-admin_profile-click' then 'WW_CAPT_benefits-admin'
            when campaign = 'WW_CAPT_payroll-demo_click' then 'WW_CAPT_payroll-demo'
            when campaign = 'WW_CAPT_remote-work_demo_click' then 'WW_CAPT_remote-work'
            when campaign = 'WW_CAPT_entity-mgmt_profile-click' then 'WW_CAPT_entity-mgmt'
            when campaign = 'WW_CAPT_human-resources_pricing_click' then 'WW_CAPT_human-resources'
            when campaign = 'WW_CAPT_human-resources_demo_click' then 'WW_CAPT_human-resources'
            when campaign = 'WW_CAPT_remote-work_pricing_click' then 'WW_CAPT_remote-work'
            when campaign = 'ww_capt_onboarding_profile-click' then 'WW_CAPT_onboarding'
            when campaign = 'WW_CAPT_workforce-mgmt_pricing_click' then 'WW_CAPT_workforce-mgmt'
            when campaign = 'WW_CAPT_onboarding_pricing-click' then 'WW_CAPT_onboarding'
            when campaign = 'WW_CAPT_workforce-mgmt_demo_click' then 'WW_CAPT_workforce-mgmt'
            when campaign = 'WW_CAPT_compensation-mgmt_pricing-click' then 'WW_CAPT_compensation-mgmt'
            when campaign = 'WW_CAPT_onboarding_demo-click' then 'WW_CAPT_onboarding'
            when campaign = 'WW_CAPT_payroll-pricing_click' then 'WW_CAPT_payroll'
            else campaign
        end as campaign,
        sum(case when category = 'attribution_uniques' then occurences else 0 end) AS attribution_uniques,
        sum(case when category = 'attribution_demo_booked' then occurences else 0 end) AS attribution_demo_booked,
        sum(case when category = 'attribution_demo_completed' then occurences else 0 end) AS attribution_demo_completed,
        sum(case when category = 'attribution_sqo' then occurences else 0 end) AS attribution_sqo,
        sum(case when category = 'attribution_closed_won' then occurences else 0 end) AS attribution_closed_won
    from unioned
    group by 1,2,3,4
    order by 1 desc, 3,4