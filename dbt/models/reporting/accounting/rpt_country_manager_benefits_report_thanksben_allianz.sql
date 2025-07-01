-- rpt_country_manager_benefits_report_thanksben_allianz

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'accounting',
    tags = ['hourly']
) }}

with deel_invoice as (
    select
        f.contract_id,
        date_trunc(month, c.issued_at) as month,
        sum(f.total * 0.95) as invoice_health_allowance_plan_cost
    from {{ ref('fact_hourly_report') }} as f
        left join {{ ref('dim_child_invoices') }} as c
            on f.invoice_id = c.invoice_id
    where
        f.type in ('health_allowance_plan_cost')
        and c.status in ('paid', 'processing')
    group by all
),

fact_ba_benefits as (
    select
        contract_id,
        min(offered_or_contract_started_at) as benefits_start_at,
        min(offering_ended_or_contract_terminated_at) as benefits_end_at,
        count(distinct client_selected_plan_name) > 1 as has_many_benefits_plans,
        array_agg(distinct client_selected_plan_name) as client_selected_plan_name_array,
        client_selected_plan_name_array[0]::string as client_selected_plan_name,
        status as benefits_status
    from {{ ref('fact_ba_benefits') }}
    where
        status = 'ENROLLED'
    group by all
),

base_g2n_deel as (
    select
        date_trunc(month, g2nr.work_cycle_start) as month,
        g2ni.contract_oid,
        g2ni.contract_id,
        dee.country_code,
        c.eor_legal_name,

        fbb.client_selected_plan_name_array,
        fbb.client_selected_plan_name,
        fbb.benefits_start_at,
        fbb.benefits_end_at,
        fbb.benefits_status,
        fbb.has_many_benefits_plans,

        coalesce(sum(g2ni.net_addition), 0) as g2n_net_addition,
        coalesce(sum(g2ni.healthcare_benefit_in_kind), 0) as g2n_healthcare_benefit,
        g2n_healthcare_benefit + g2n_net_addition as g2n

    from {{ ref('gross_to_net_payroll_reports') }} as g2nr
        left join {{ ref('gross_to_net_payroll_report_items') }} as g2ni
            on g2nr.g2n_report_id = g2ni.g2n_report_id
        left join {{ ref('dim_payroll_entities') }} as dee
            on g2nr.client_legal_entity_id = dee.payroll_legal_entity_id
        left join fact_ba_benefits as fbb
            on g2ni.contract_id = fbb.contract_id
        left join {{ref('dim_eor_contracts')}} as c
            on g2ni.contract_oid = c.contract_oid
    group by all
    having
        abs(g2n) > 0
),

netsuite_currency as (
    select
        c1.symbol as transaction_currency,
        c2.symbol as base_currency,
        dc.alpha_2 as mapping_country_code,
        cr.fx_source_method,
        cr.exchange_rate,
        1 / cr.exchange_rate as exchange_rate_1,
        cr.effective_date,
        date_trunc(month, cr.effective_date) as month

    from {{ ref('stg_netsuite_deel__currency_rate') }} as cr
        left join {{ ref('stg_netsuite_deel__currencies') }} as c1
            on cr.transaction_currency_id = c1.currency_id
        left join {{ ref('stg_netsuite_deel__currencies') }} as c2
            on cr.base_currency_id = c2.currency_id
        left join {{ ref('dim_country') }} as dc
            on c1.symbol = dc.currency_code
    where
        base_currency in ('USD')
        and cr.effective_date = last_day(cr.effective_date)
),

final as (
    select
    -- IDs
        {{ dbt_utils.generate_surrogate_key(['d.contract_oid', 'd.month']) }} as unique_key,
        d.contract_oid,
        d.contract_id,
        -- Strings
        d.eor_legal_name,
        d.country_code,
        d.client_selected_plan_name,
        d.benefits_status,
        -- Numerics
        c.exchange_rate,
        d.g2n_net_addition,
        d.g2n_healthcare_benefit,
        d.g2n,
        di.invoice_health_allowance_plan_cost,

        -- Booleans
        d.has_many_benefits_plans,

        -- Dates
        d.month,
        d.benefits_start_at,
        d.benefits_end_at,
        c.effective_date,
        -- Timestamps
        -- Semi-structured data
        d.client_selected_plan_name_array
    from base_g2n_deel as d
        left join netsuite_currency as c
            on
                d.country_code = c.mapping_country_code
                and d.month = c.month
        left join deel_invoice as di
            on
                d.contract_id = di.contract_id
                and d.month = di.month
)

select *
from final
