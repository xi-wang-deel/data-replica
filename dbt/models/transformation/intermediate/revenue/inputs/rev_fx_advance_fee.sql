-- rev_fx_advance_fee

{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
) }}

with conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate as fx_rate_from_forex
    from {{ ref('int_forex') }}
),

org_map as (
    select
        date,
        contractor_profile_id,
        contract_id,
        organization_id,
        count(*) over (partition by contractor_profile_id, date) as org_count
    from {{ ref('temp_contract_profile_org_mapping') }}
    group by 1, 2, 3, 4
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['tr.transaction_id', 'om.contract_id']) }} as unique_key,
        null as line_item_id,
        tr.transaction_id,
        tr.invoice_id,
        om.contract_id,
        om.organization_id as organization_id,
        12 as revenue_stream_id,
        a.advance_id,

        -- Strings
        tr.currency,
        null as line_item_type,
        null as invoice_status,
        tr.used_psp as payment_method,

        -- Numbers
        iff(tr.currency not like 'USD%' and tr.currency_fx_rate = 1, c.fx_rate_from_forex, tr.currency_fx_rate) as fx_rate,
        div0null(abs(tr.amount), coalesce(om.org_count, 1)) * 0.006 as amount_in_local_currency,
        amount_in_local_currency / fx_rate as revenue_in_usd,

        -- Timestamps
        tr.created_at::date as revenue_date,
        tr.created_at::date as sales_revenue_date

    from
        {{ ref('int_transactions') }} as tr
        inner join {{ ref('stg_deel_public__repayments') }} as r
            on tr.repayment_id = r.repayment_id
        inner join {{ ref('stg_deel_public__advances') }} as a
            on r.advance_id = a.advance_id
        left join conversion as c
            on
                tr.currency = c.to_currency
                and tr.created_at::date = c.conversion_date
        left join org_map as om
            on
                tr.created_at::date = om.date::date
                and tr.profile_id = om.contractor_profile_id
    where
        tr.contract_id = -206
        and tr.transaction_type = 'pay_out'
)

select *
from final
