{{config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["postgres_rds_dimensions", "transform"]
)}}

with first_date_for_organization_profiles_input as (
    select
        pt.organization_id,
        min(pp.created_at) first_profile_date
    from
        {{active_snapshot('teams_snapshot')}} pt
        join {{active_snapshot('team_profile_snapshot')}} ptp
            on ptp.team_id = pt.team_id
        join {{active_snapshot('profile_snapshot')}} pp
            on pp.profile_id = ptp.profile_id
    where
        pp.created_at is not null
    group by 1
),

first_date_for_organization_contracts_input as (
    select
        pt.organization_id,
        min(pc.created_at) first_contract_date
    from
        {{active_snapshot('teams_snapshot')}} pt
        join {{active_snapshot('contract_snapshot')}} pc
            on pc.team_id = pt.team_id
    where
        pc.created_at is not null
    group by 1
),

first_date_for_organization_invoices_input as (
    select
        pt.organization_id,
        min(pi.created_at) first_invoice_date
    from
        {{active_snapshot('teams_snapshot')}} pt
        join {{active_snapshot('invoices_snapshot')}} pi
            on pi.team_id = pt.team_id
    where
        pi.created_at is not null
    group by 1
),

first_date_for_organization as (
    select pt.organization_id, min(
        least(
            coalesce(pt.created_at, '2999-12-31'),
            coalesce(pi.first_profile_date, '2999-12-31'),
            coalesce(ci.first_contract_date, '2999-12-31'),
            coalesce(ii.first_invoice_date, '2999-12-31')
            )) first_org_date
    from
        {{active_snapshot('teams_snapshot')}} pt
        left join first_date_for_organization_profiles_input pi
            on pi.organization_id = pt.organization_id
        left join first_date_for_organization_contracts_input ci
            on ci.organization_id = pt.organization_id
        left join first_date_for_organization_invoices_input ii
            on ii.organization_id = pt.organization_id
    group by 1
    order by 1 desc
)

select distinct
       po.organization_id,
       coalesce(fdfo.first_org_date, po.created_at) as created_date,
       ssa.account_id,
       po.name,
       po.extracted_legal_company_name as legal_company_name,
       po.extracted_domain as domain,
       po.type,
       ssa.account_name,
       ssa.billing_country_code,
       ssa.source,
       ssa.company_size_segment,
       ssa.industry as industry,
       ssa.owner_id,
       ssu_ao.user_name account_owner,
       ssa.csm_id,
       ssu_csm.user_name csm,
       ssa.cs_customer_tier,
       first_value(fil.channel_last_touch) over(partition by po.organization_id order by fil.lead_created_date desc) marketing_channel,
       first_value(fil.campaign_last_touch) over(partition by po.organization_id order by fil.lead_created_date desc) marketing_campaign,
       first_value(fil.ad_last_touch) over(partition by po.organization_id order by fil.lead_created_date desc) marketing_ad
from {{active_snapshot('organizations_snapshot')}} po
left join {{ active_snapshot('salesforce_accounts_snapshot') }} psa on psa.organization_id = po.organization_id
left join {{ref('stg_salesforce_accounts')}} ssa on ssa.account_id = psa.sf_account_id
left join {{ref('stg_salesforce_users')}} ssu_ao on ssu_ao.user_id = ssa.owner_id
left join {{ref('stg_salesforce_users')}} ssu_csm on ssu_csm.user_id = ssa.csm_id
left join {{ref('stg_salesforce_opportunities')}} sso on sso.account_id = ssa.account_id
left join {{ref('fact_inbound_leads')}} fil on fil.opportunity_id = sso.opportunity_id
left join first_date_for_organization fdfo on fdfo.organization_id = po.organization_id and first_org_date is not null