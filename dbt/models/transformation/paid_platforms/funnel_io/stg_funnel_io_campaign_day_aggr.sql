{{config({
    "schema": "attribution",
    "tags": ["attribution_model"]
  })
}}

select
    ficd.date as day,
    11111111 as campaign_id,
    case
        when ficd.custom_campaign = 'Onboarding' then 'WW_CAPT_onboarding'
        when ficd.custom_campaign = 'HR Analytics' then 'WW_CAPT_hr-analytics'
        when ficd.custom_campaign = 'Payroll' then 'WW_CAPT_payroll'
        when ficd.custom_campaign = 'Benefits Administration' then 'WW_CAPT_benefits-admin'
        when ficd.custom_campaign = 'Contractor Management' then 'WW_CAPT_contractor-mgmt'
        when ficd.custom_campaign = 'Human Resources' then 'WW_CAPT_human-resources'
        when ficd.custom_campaign = 'Remote Work' then 'WW_CAPT_remote-work'
        when ficd.custom_campaign = 'Compensation Management' then 'WW_CAPT_compensation-mgmt'
        when ficd.custom_campaign = 'Workforce Management' then 'WW_CAPT_workforce-mgmt'
        when ficd.custom_campaign = 'Entity Management' then 'WW_CAPT_entity-mgmt'
        else ficd.custom_campaign
    end as campaign_name,
    case
        when ficd.traffic_source = 'Quora'
            then 'quora_paid_ads'
        when ficd.traffic_source = 'Capterra'
            then 'capterra'
    end as channel,
    sum(ficd.clicks) as clicks,
    sum(ficd.impressions) as impressions,
    sum(zeroifnull(ficd.conversions)) as conversions,
    sum(ficd.cost) as amount_usd
--from FUNNEL_RAW.FUNNEL__MPFTT2W6LVLWQR0IVXD.FUNNEL_IO_CAMPAIGN_DAY ficd
from {{ source('FUNNEL__MPFTT2W6LVLWQR0IVXD','funnel_io_campaign_day') }} ficd
group by 1,2,3,4
order by 1 desc