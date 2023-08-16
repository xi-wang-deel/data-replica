-- churn_and_retention_quarterly

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'success',
    tags = ['hourly']
  )
}}

with churn_and_retention as (
    select *
    from {{ ref('int_churn_and_retention_quarterly') }}
),

contracts as (
    select *
    from {{ ref('stg_deel_public__contract') }}
),

final as (
    select
        cc.unique_key,
        cc.analysed_quarter,
        cc.contract_id,
        c.contract_oid,
        cc.contract_activity_type,
        cc.is_contract_churn_final,
        cc.organization_activity_type,
        cc.is_org_churn_final,
        c.contract_type,
        c.contract_type_group,
        c.country as contract_country,
        cc.is_contract_free,
        cc.contract_first_quarter,
        cc.is_contract_first_quarter,
        cc.is_contract_saved,
        cc.organization_id,
        cc.org_first_quarter,
        cc.is_org_first_quarter,
        cc.prev_org_churn_quarter,
        cc.contracts_expected,
        cc.contracts_new,
        cc.contracts_upsell,
        cc.contracts_price_up,
        cc.contracts_flat,
        cc.contracts_price_down,
        cc.contracts_no_payment,
        cc.contracts_realized,
        cc.contracts_retained,
        cc.current_months,
        cc.mrr_expected,
        cc.mrr_new,
        cc.mrr_upsell,
        cc.mrr_price_up,
        cc.mrr_flat,
        cc.mrr_price_down,
        cc.mrr_no_payment,
        cc.mrr_retained,
        cc.mrr_realized,
        cc.mrr_diff,
        cc.orgs_expected,
        cc.orgs_new,
        cc.orgs_growth,
        cc.orgs_flat,
        cc.orgs_contraction,
        cc.orgs_churned,
        cc.orgs_retained,
        cc.orgs_active
    from
        churn_and_retention as cc
        left join contracts as c
            on cc.contract_id = c.contract_id
)

select *
from final
