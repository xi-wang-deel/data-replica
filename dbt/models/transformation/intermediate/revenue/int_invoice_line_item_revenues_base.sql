--int_invoice_line_item_revenues_base.sql
{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly'],
) }}

{% set manual_stream_ids = ('115', '144', '78', '55', '84')
    %}
--Manual streams have inputs from Payroll Add-ons, Mobility Services and Deel Engage that can impact in line item reporting
with deel_it_revenues as (
        select
        -- IDs
        unique_key,
        line_item_id,
        invoice_id,
        contract_id,
        organization_id,
        revenue_stream_id,

        -- Strings
        type as line_item_type,
        description,
        currency,
        invoice_status,

        -- Dates
        revenue_date,
        null as revenue_date_ts,
        sales_revenue_date,

        --Booleans
        true as is_revenue_recognizable,

        --Numbers
        conversion_rate,
        amount_in_local_currency,
        revenue_in_usd
    from {{ ref('int_rev_deel_it') }}
),

base_line_items as (
    select * from {{ ref('int_standard_line_item_revenues') }}
    union all
    select * from {{ ref('int_deferred_line_item_revenues') }}
    union all
    select * from {{ ref('int_rev_eor_mob_monthly_fee') }}
    union all
    select * from {{ ref('int_rev_benefits') }}
    union all
    select * from {{ ref('int_rev_deel_talent') }}
    union all
    select * from deel_it_revenues
),

manual_inputs as (
    select
        -- IDs
        unique_key,
        null as line_item_id,
        invoice_id,
        null as contract_id,
        null as organization_id,
        revenue_stream_id,

        -- Strings
        'manual_inputs' as line_item_type,
        null as description,
        currency,
        null as invoice_status,

        -- Dates
        revenue_date,
        null as revenue_date_ts,
        sales_revenue_date,

        --Booleans
        true as is_revenue_recognizable,

        --Numbers
        fx_rate as conversion_rate,
        amount_in_local_currency,
        amount_usd as revenue_in_usd
    from {{ ref('stg_google_sheets_deel__revenues_manual_input') }}
    where revenue_stream_id in {{ manual_stream_ids }}
),

final as (
    select * from base_line_items
    union all
    select * from manual_inputs
)

select
    *,
    true as is_ready_to_switch,
from final
