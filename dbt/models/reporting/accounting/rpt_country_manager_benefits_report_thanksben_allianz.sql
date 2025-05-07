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
        f.total * 0.95 as invoice_health_allowance_plan_cost,
        date_trunc(month, c.issued_at) as month
    from {{ ref('fact_hourly_report') }} as f
        left join {{ ref('dim_child_invoices') }} as c
            on f.invoice_id = c.invoice_id
    where
        f.type in ('health_allowance_plan_cost')
        and c.status in ('paid', 'processing')
),

fact_ba_benefits as (
    select
        start_at,
        end_at,
        client_selected_plan_name,
        contract_id,
        status
    from {{ ref('fact_ba_benefits') }}
    where
        status = 'ENROLLED'
),

base_g2n_deel as (
    select
        date_trunc(month, gross_to_net_payroll_reports.work_cycle_start) as month,
        gross_to_net_payroll_reports.work_cycle_start,
        gross_to_net_payroll_report_items.contract_oid,
        dim_deel_employment_entities.country_code,
        gross_to_net_payroll_report_items.net_addition as g2n_net_addition,
        gross_to_net_payroll_report_items.healthcare_benefit_in_kind as g2n_healthcare_benefit,
        coalesce(g2n_healthcare_benefit, 0) + coalesce(g2n_net_addition, 0) as g2n,
        array_agg(distinct fact_ba_benefits.client_selected_plan_name) as client_selected_plan_name_array,
        client_selected_plan_name_array[0]::string as client_selected_plan_name,
        di.invoice_health_allowance_plan_cost,
        fact_ba_benefits.start_at as benefits_start_at,
        fact_ba_benefits.end_at as benefits_end_at,
        fact_ba_benefits.status as benefits_status
    from {{ ref('gross_to_net_payroll_reports') }} as gross_to_net_payroll_reports
        left join {{ ref('gross_to_net_payroll_report_items') }} as gross_to_net_payroll_report_items
            on gross_to_net_payroll_reports.g2n_report_id = gross_to_net_payroll_report_items.g2n_report_id
        left join {{ ref('dim_payroll_entities') }} as dim_deel_employment_entities
            on gross_to_net_payroll_reports.client_legal_entity_id = dim_deel_employment_entities.payroll_legal_entity_id
        left join fact_ba_benefits
            on gross_to_net_payroll_report_items.contract_id = fact_ba_benefits.contract_id
        left join deel_invoice as di
            on gross_to_net_payroll_report_items.contract_id = di.contract_id
    where
        abs(coalesce(g2n_net_addition, 0) + coalesce(g2n_healthcare_benefit, 0)) > 0
    group by all
),

netsuite_currency as (
    select
        c1.symbol as transaction_currency,
        c2.symbol as base_currency,
        dc.alpha_2 as mapping_country_code,
        fx_source_method,
        exchange_rate,
        1 / exchange_rate as exchange_rate_1,
        effective_date,
        date_trunc(month, effective_date) as month

    from {{ ref('stg_netsuite_deel__currency_rate') }} as cr
        left join {{ ref('stg_netsuite_deel__currencies') }} as c1
            on cr.transaction_currency_id = c1.currency_id
        left join {{ ref('stg_netsuite_deel__currencies') }} as c2
            on cr.base_currency_id = c2.currency_id
        left join {{ ref('dim_country') }} as dc
            on c1.symbol = dc.currency_code
    where
        base_currency in ('USD')
        and effective_date = last_day(effective_date)
),

final as (
    select
    -- IDs
        {{ dbt_utils.generate_surrogate_key(['d.contract_oid', 'd.month']) }} as unique_key,
        d.contract_oid,
        -- Strings
        d.country_code,
        d.client_selected_plan_name,
        d.benefits_status,
        -- Numerics
        c.exchange_rate,
        d.g2n_net_addition,
        d.g2n_healthcare_benefit,
        d.g2n,
        d.invoice_health_allowance_plan_cost,

        -- Booleans

        -- Dates
        d.month,
        d.benefits_start_at,
        d.benefits_end_at,
        d.work_cycle_start,
        c.effective_date,
        -- Timestamps
        -- Semi-structured data
        d.client_selected_plan_name_array
    from base_g2n_deel as d
        left join netsuite_currency as c
            on
                d.country_code = c.mapping_country_code
                and d.month = c.month
)

select *
from final
