-- rev_advance_fee.sql

{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
) }}

with advances as (
    select
        advance_id,
        advance_amount,
        contract_id,
        discount_rate,
        profile_id,
        discount_amount
    from {{ ref('stg_deel_public__advances') }}
),

transactions as (
    select
        transaction_id,
        created_at::date as created_date,
        created_at,
        invoice_id,
        team_id,
        currency,
        used_psp as payment_method,
        advance_id

    from {{ ref('int_transactions') }}
    where
        contract_id = -210
        and transaction_type = 'pay_in'
),

org_map as (
    select
        team_id,
        organization_id
    from {{ ref('base_team') }}
),

contract_id_map as (
    select
        contract_id,
        team_id
    from {{ ref('stg_deel_public__contract') }}
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['tr.transaction_id', 'tr.invoice_id', 'a.contract_id']) }} as unique_key,
        null as line_item_id,
        tr.transaction_id,
        tr.invoice_id,
        a.contract_id,
        om.organization_id as organization_id,
        1 as revenue_stream_id,

        -- Strings
        currency,
        null as line_item_type,
        null as invoice_status,
        tr.payment_method,

        -- Numbers
        1 as fx_rate,
        a.discount_amount as amount_in_local_currency,
        a.discount_amount / fx_rate as revenue_in_usd,

        -- Timestamps
        tr.created_date as revenue_date,
        tr.created_date as sales_revenue_date,
        tr.created_at as revenue_date_ts

    from
        transactions as tr
        inner join advances as a
            on tr.advance_id = a.advance_id
        left join contract_id_map as c
            on a.contract_id = c.contract_id
        left join org_map as om
            on c.team_id = om.team_id
)


select *
from final
