--int_gp_revenue_landing.sql
{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['daily']
)
}}

with minimum_fee_forecast as ( --Get forecasted revenue for minimum fee at entity level
    select *
    from {{ ref('gp_revenue_forecast') }}
    where fee_type = 'minimum_fee'
),

regular_fee_forecast as ( --Get forecasted revenue for regular fee at single worker contract level
    select *
    from {{ ref('gp_revenue_forecast') }}
    where fee_type = 'regular_fee'
),

msa_contracts as ( --Get mapping of single worker contract/legal_entities with MSA contracts
    select distinct
        client_legal_entity_id,
        msa_contract_id
    from {{ ref('int_contracts') }}
    where
        msa_contract_id is not null
        and payroll_legal_entity_id is not null
),

msa_contract_association as ( --Assign MSA contract to worker contracts
    select
        f.month_to_forecast,
        f.forecast_day,
        f.fee_type,
        f.unit_id,
        c.msa_contract_id,
        f.landing_forecast_amount_usd
    from minimum_fee_forecast as f
        left join msa_contracts as c
            on f.unit_id = c.client_legal_entity_id

    union all

    select
        f.month_to_forecast,
        f.forecast_day,
        f.fee_type,
        f.unit_id,
        c.msa_contract_id,
        f.landing_forecast_amount_usd
    from regular_fee_forecast as f
        left join {{ ref('int_contracts') }} as c
            on f.unit_id = c.contract_id
),

landing_forecast_by_msa_contract as ( --Gets aggregation of forecasted revenue by MSA contract
    select
        month_to_forecast,
        forecast_day,
        msa_contract_id as contract_id,
        sum(landing_forecast_amount_usd) as landing_forecast_amount_usd
    from msa_contract_association
    group by all
),

realized_revenue as ( --Gets actual realized revenue by msa contract
    select
        contract_id,
        sum(revenue_in_usd) as revenue_in_usd
    from {{ ref('fact_revenues_base') }}
    where
        revenue_stream_id = 36
        and date_trunc(month, revenue_date) = date_trunc('month', current_date)
    group by 1
),

final as ( --Gets final output
    select
        coalesce(p.month_to_forecast, date_trunc('month', current_date)) as landing_forecast_month,
        coalesce(p.contract_id, r.contract_id) as contract_id,
        'Global Payroll Monthly Fee' as new_revenue_stream,
        round(coalesce(p.landing_forecast_amount_usd, 0), 2) as landing_forecast_amount_usd,
        round(coalesce(r.revenue_in_usd, 0), 2) as realized_revenue_usd
    from landing_forecast_by_msa_contract as p
        full outer join realized_revenue as r
            on p.contract_id = r.contract_id
)

select
    *,
    {{ dbt_utils.generate_surrogate_key(['landing_forecast_month', 'contract_id', 'new_revenue_stream']) }} as unique_key
from final
