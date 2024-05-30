-- int_deel_advances_repaid_by_failed_invoices.sql

{{
  config(
    materialized = 'table',
    schema = 'deel_advance',
    tags = ['hourly', 'fintech']
  )
}}

with deleted_invoice_pay_ins as (
    select
        transaction_id,
        item_id,
        profile_id,
        created_at
    from {{ ref('stg_deel_public__transactions') }}
    where
        transaction_type = 'pay_in'
        and is_integer(try_to_number(item_id)) -- make sure this is an invoice_id
        -- we are interested in deleted transactions here (eg., invoice failed)
        and deleted_at is not null
),

user_aggregated_deleted_invoice_pay_ins as (
    select
        profile_id,
        date_trunc('second', created_at) as created_second,
        array_agg(transaction_id) within group (order by transaction_id) as failed_transaction_ids,
        array_agg(item_id) within group (order by item_id) as failed_invoice_ids
    from deleted_invoice_pay_ins
    group by 1, 2
),

advance_settlements as (
    select
        transaction_id,
        profile_id,
        advance_id,
        repayment_id,
        created_at,
        date_trunc('second', created_at) as created_second
    from {{ ref('stg_deel_public__transactions') }}
    where transaction_type = 'pay_out'
    -- Advances fee, Advances contract
    and contract_id in (-209, -210)
),

final as (
    select
        -- IDs
        a.advance_id,
        uadipi.profile_id,

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data
        array_union_agg(uadipi.failed_transaction_ids) as failed_transaction_ids,
        array_union_agg(uadipi.failed_invoice_ids) as failed_invoice_ids
    from user_aggregated_deleted_invoice_pay_ins as uadipi
        left join advance_settlements as a
            on uadipi.profile_id = a.profile_id
            -- hacky join condition that assumes settlements happen *immediately* when pay-in transactions are created
            -- here we give an (*arbitrary*) 2-second window for the matching
            and a.created_at between uadipi.created_second and dateadd('second', 2, uadipi.created_second)
    where a.transaction_id is not null
    group by 1, 2
)

select *
from final
