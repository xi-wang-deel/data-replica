--int_rev_deel_talent.sql

{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly']
) }}

{% set deel_talent_types = (
    'DEEL_TALENT_TP_SAAS_FEE_ONE_OFF', 'DEEL_TALENT_CLIENT_SAAS_FEE_ONE_OFF')
    %}


with line_item as (
    select *
    from {{ ref('stg_deel_public__invoice_line_item') }}
    where type in {{ deel_talent_types }}
),

line_item_revenue_mapping as (
    select *
    from {{ ref('line_item_revenue_mapping') }}
    where line_item_revenue_source in ('special') and line_item_type in {{ deel_talent_types }}
),

child_invoices as (
    select * from {{ ref('int_child_invoices') }} 
    where status in ('open', 'pending', 'processing', 'paid', 'credited', 'refunded')
),

dates as (
    select distinct date_trunc('month', date) as date_month
    from {{ ref('int_date') }}
),

final as (
    select
    -- IDs
        li.line_item_id,
        li.invoice_id,
        null as contract_id,
        ci.organization_id,
        mp.revenue_stream_id,

        -- Strings
        li.type as line_item_type,
        li.description,
        ci.currency,
        ci.status as invoice_status,

        -- Dates
        --Determining the different recognition dates
        ci.issued_at::date as revenue_date,
        ci.issued_at as revenue_date_ts,
        ci.issued_at::date as sales_revenue_date,

        --Booleans
        --Determining the different recognition types separating them by blocks
        true as is_revenue_recognizable,

        --Numbers
        ci.conversion_rate,
        -- ruling for 20% recognition for Talent Partner fees
        case when li.type like 'DEEL_TALENT_TP_SAAS_FEE_%' then li.total * 0.2 else li.total end as amount_in_local_currency,
        div0null(amount_in_local_currency, ci.conversion_rate) as revenue_in_usd

    from line_item as li
        left join child_invoices as ci
            on li.invoice_id = ci.invoice_id
        left join line_item_revenue_mapping as mp
            on li.type = mp.line_item_type
    where
        mp.line_item_revenue_source = 'special'
        and ci.status is not null
)

select
    {{ dbt_utils.generate_surrogate_key(['line_item_id', 'invoice_id', 'revenue_date']) }} as unique_key,
    *
from final
