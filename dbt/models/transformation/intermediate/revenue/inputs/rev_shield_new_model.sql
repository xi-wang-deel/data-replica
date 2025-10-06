-- rev_shield_new_model.sql

{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
) }}

-- 5
with final as (
    select
        -- IDs
        hr.hourly_report_id as line_item_id,
        inv.transaction_id,
        inv.invoice_id,
        hr.shield_source_contract_id as contract_id,
        inv.organization_id,
        5 as revenue_stream_id,

        -- Strings
        hr.currency,
        null as line_item_type,
        inv.status as invoice_status,
        inv.payment_method,

        -- Numbers
        hr.fx_rate,
        sum(hr.total) as amount_in_local_currency,
        sum(hr.total_usd) as revenue_in_usd,

        -- Timestamps
        coalesce(hr.service_period, inv.issued_at)::date as revenue_date,
        coalesce(hr.service_period, inv.issued_at) as revenue_date_ts,
        coalesce(hr.service_period, inv.issued_at)::date as sales_revenue_date
    from
        {{ ref('int_child_invoices') }} as inv
        inner join {{ ref('stg_deel_public__contract') }} as c
            on
                inv.contract_id = c.contract_id
                and c.contract_type = 'shield_msa'
        inner join {{ ref('int_hourly_report') }} as hr
            on inv.invoice_id = hr.invoice_id
    where
        inv.status in ('pending', 'preprocessing', 'processing', 'paid')
        and inv.type not in ('EOR_DEPOSIT', 'CREDIT_NOTE')
        and hr.type = 'management_fee'
    group by all

    union all

    select
        -- IDs
        null as line_item_id,
        inv.transaction_id,
        inv.invoice_id,
        inv.contract_id,
        inv.organization_id,
        5 as revenue_stream_id,

        -- Strings
        inv.currency,
        null as line_item_type,
        inv.status as invoice_status,
        inv.payment_method,

        -- Numbers
        inv.conversion_rate as fx_rate,
        sum(inv.amount) as amount_in_local_currency,
        sum(inv.amount_usd) as revenue_in_usd,

        -- Timestamps
        inv.issued_at::date as revenue_date,
        inv.issued_at as revenue_date_ts,
        inv.issued_at::date as sales_revenue_date
    from
        {{ ref('int_child_invoices') }} as inv
    left join {{ ref('int_hourly_report') }} as hr
            on inv.invoice_id = hr.invoice_id

    where
        inv.status in ('pending', 'preprocessing', 'processing', 'paid')
        and inv.type = 'SHIELD_PERCENTAGE_MANAGEMENT_FEE'
        and hr.type is null
        --There are a few cases that is not flowing in hourly reports being exclusively in invoices
    group by all
)

select
    *,
    {{ dbt_utils.generate_surrogate_key(['invoice_id', 'line_item_id', 'contract_id']) }} as unique_key
from final
