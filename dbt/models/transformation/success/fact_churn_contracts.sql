{{
  config(
    materialized = 'table',
    schema = 'success',
    tags = ['hourly']
  )
}}

with churn_contracts as (
    select *
    from {{ ref('int_churn_contracts') }}
),

vitally_churn_monthly as (
    select *
    from {{ ref('int_vitally_churn_monthly') }}
),

final as (
    select
        c.analysed_month,
        c.contract_id,
        c.contract_activity_type,
        c.organization_activity_type,
        c.is_org_churn_final,
        c.contract_type,
        c.contract_type_group,
        c.contract_country,
        c.is_contract_free,
        c.is_discount_end,
        c.contract_first_month,
        c.is_contract_first_month,
        c.contract_completed_at,
        c.is_contract_completed_month,
        c.is_contract_completed,
        c.contract_status,
        c.contract_end_type,
        c.is_contract_saved,
        c.organization_id,
        c.org_first_month,
        c.is_org_first_month,
        c.prev_org_churn_month,
        vc.churned_reason,
        vc.churned_sub_reason,
--         vc.churned_addressable,
        c.revenue_stream,
        c.local_currency,
        c.contracts_expected,
        c.contracts_new,
        c.contracts_upsell,
        c.contracts_price_up,
        c.contracts_flat,
        c.contracts_price_down,
        c.contracts_at_risk,
        c.contracts_no_payment,
        c.contracts_realized,
        c.contracts_retained,
        c.mrr_expected,
        c.mrr_new,
        c.mrr_upsell,
        c.mrr_price_up,
        c.mrr_flat,
        c.mrr_price_down,
        c.mrr_at_risk,
        c.mrr_no_payment,
        c.mrr_retained,
        c.mrr_realized,
        c.mrr_diff,
        c.orgs_expected,
        c.orgs_new,
        c.orgs_growth,
        c.orgs_flat,
        c.orgs_contraction,
        c.orgs_at_risk,
        c.orgs_return,
        c.orgs_churned,
        c.orgs_retained,
        c.orgs_active
    from
        churn_contracts c
        left join vitally_churn_monthly vc
            on c.organization_id = vc.organization_id
            and c.analysed_month = vc.month
)

select *
from final
