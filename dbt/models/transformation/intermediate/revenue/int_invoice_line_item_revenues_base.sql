--int_invoice_line_item_revenues_base.sql
{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly'],
) }}

{% set manual_stream_ids = ('115', '144', '78', '55', '84')
    %}
--Manual streams have inputs from Payroll Add-ons, Mobility Services and Deel Engage that can impact in line item reporting
{% set ready_to_switch =
    ('9', '28', '5','76',
    '135','57','10','59',
    '133','136','34',
    '134','44','146','70','51',
    '45','40','82','37','80',
    '63','113','43','58','112',
    '62','85','60','111','114',
    '139','67','69','84','149',
    '75','137','42','131', '180', '181',
    '138', '132', '140', '141', '178',
    '179', '176', '177', '145', '81',
    '79', '65', '64', '46', '36', '147', '148', '182',
    '183', '71', '144', '56',
    '170', '174', '173', '78', '73',
    '54', '55', '172', '150', '83',
    '38', '115', '76', '135', '5')
    %}

with base_line_items as (
    select * from {{ ref('int_standard_line_item_revenues') }}
    union all
    select * from {{ ref('int_deferred_line_item_revenues') }}
    union all
    select * from {{ ref('int_rev_eor_mob_monthly_fee') }}
    union all
    select * from {{ ref('int_rev_benefits') }}
    union all
    select * from {{ ref('int_rev_deel_talent') }}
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
    coalesce(revenue_stream_id in {{ ready_to_switch }}, false) as is_ready_to_switch
from final
