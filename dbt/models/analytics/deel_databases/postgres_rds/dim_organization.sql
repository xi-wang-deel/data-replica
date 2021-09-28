{{config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["postgres_rds_dimensions", "transform"]
)}}

with deduped_accounts as (
    select deel_organization_id, min(account_id) account_id
    from {{ref('stg_salesforce_accounts')}}
    group by 1
)
select distinct po.id,
       coalesce(som.sfdc_id, da.account_id) sf_account_id,
       po.name,
       po.legal_company_name,
       po.domain,
       po.type,
       first_value(ssa.source) over(partition by po.id order by fil.sf_lead_created_date desc) as source,
       first_value(ssa.company_size_segment) over(partition by po.id order by fil.sf_lead_created_date desc) as company_size_segment,
       first_value(ssa.industry) over(partition by po.id order by fil.sf_lead_created_date desc) as industry,
       first_value(fil.channel_last_touch) over(partition by po.id order by fil.sf_lead_created_date desc) marketing_channel,
       first_value(fil.campaign_last_touch) over(partition by po.id order by fil.sf_lead_created_date desc) marketing_campaign,
       first_value(fil.ad_last_touch) over(partition by po.id order by fil.sf_lead_created_date desc) marketing_ad
from {{ref('public_organizations')}} po
left join {{ref('sfdc_org_map')}} som on som.org_id = po.id
left join deduped_accounts da on da.deel_organization_id = po.id
left join {{ref('stg_salesforce_accounts')}} ssa on ssa.account_id = coalesce(som.sfdc_id, da.account_id)
left join {{ref('stg_salesforce_opportunities')}} sso on sso.account_id = ssa.account_id
left join {{ref('fact_inbound_leads')}} fil on fil.opportunity_id = sso.opportunity_id