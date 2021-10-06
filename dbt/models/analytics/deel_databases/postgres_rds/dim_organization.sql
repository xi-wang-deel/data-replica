{{config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["postgres_rds_dimensions", "transform"]
)}}

select distinct po.id organization_id,
       ssa.account_id,
       po.name,
       po.legal_company_name,
       po.domain,
       po.type,
       ssa.billing_country_code,
       ssa.source,
       ssa.company_size_segment,
       ssa.industry as industry,
       ssa.owner_id,
       ssu_ao.user_name account_owner,
       ssa.csm_id,
       ssu_csm.user_name csm,
       ssa.cs_customer_tier,
       first_value(fil.channel_last_touch) over(partition by po.id order by fil.lead_created_date desc) marketing_channel,
       first_value(fil.campaign_last_touch) over(partition by po.id order by fil.lead_created_date desc) marketing_campaign,
       first_value(fil.ad_last_touch) over(partition by po.id order by fil.lead_created_date desc) marketing_ad
from {{ref('public_organizations')}} po
left join {{ref('public_salesforce_accounts')}} psa on psa.organization_id = po.id
left join {{ref('stg_salesforce_accounts')}} ssa on ssa.account_id = psa.account_id
left join {{ref('stg_salesforce_users')}} ssu_ao on ssu_ao.user_id = ssa.owner_id
left join {{ref('stg_salesforce_users')}} ssu_csm on ssu_csm.user_id = ssa.csm_id
left join {{ref('stg_salesforce_opportunities')}} sso on sso.account_id = ssa.account_id
left join {{ref('fact_inbound_leads')}} fil on fil.opportunity_id = sso.opportunity_id