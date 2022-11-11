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
        vc.churned_reason,
        vc.churned_sub_reason,
        c.revenue_stream,
        c.local_currency,
        c.contracts_expected,
        c.contracts_retained,
        c.mrr_expected,
        c.mrr_retained,
        c.mrr_realized,
        c.mrr_diff,
        c.contracts_active
    from
        churn_contracts c
        left join vitally_churn_monthly vc
            on c.organization_id = vc.organization_id
            and c.analysed_month = vc.month
)

select *
from final
