{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'success',
    tags = ['hourly']
  )
}}

with churn_contracts as (
    select *
    from {{ ref('int_churn_contracts') }}
),

eor_terminations as (
    select
        c.contract_id,
        case
            when et.termination_type = 'RESIGNATION' then 'eor resignation'
            when et.termination_type = 'NORMAL' then 'eor termination'
        end as eor_termination_type
    from
        {{ ref('fact_contracts') }} c
        join {{ ref('fact_eor_contracts') }} ec
            on ec.contract_id = c.contract_id
        join {{ ref('fact_eor_terminations') }} et
            on et.eor_contract_id = ec.eor_contract_id
                and et.status != 'CANCELLED'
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
        lower(coalesce(c.contract_end_type, et.eor_termination_type)) as contract_end_type,
        c.is_contract_saved,
        c.organization_id,
        c.revenue_stream,
        c.local_currency,
        c.contracts_expected,
        c.contracts_retained,
        c.mrr_expected,
        c.mrr_retained,
        c.mrr_realized,
        c.mrr_diff,
        c.contracts_active,
        c.mrr_expected_lag,
        c.mrr_at_risk_lag,
        c.mrr_realized_lag
    from
        churn_contracts c
        left join eor_terminations et
            on et.contract_id = c.contract_id
)

select *
from final
