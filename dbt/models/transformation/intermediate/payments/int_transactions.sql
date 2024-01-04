-- int_transactions.sql

{{
  config(
    materialized = 'table',
    schema = 'payments',
    unique_key = 'transaction_id',
    tags = ['hourly']
  )
}}

with transactions as (
    select
        transaction_id,
        profile_id,
        contract_id,
        advance_id,
        item_id,
        deel_card_tx_id,
        repayment_id,

        transaction_type,
        currency,

        amount,

        pending,

        completed_at,
        created_at,
        updated_at,
        deleted_at,
        _fivetran_synced
    from {{ ref('stg_deel_public__transactions') }}
    where deleted_at is null
),

invoices as (
    select
        invoice_id,
        invoice_oid,
        team_id,
        contract_id
    from {{ ref('stg_deel_public__invoice') }}
),

contracts as (
    select
        contract_id,
        team_id
    from {{ ref('stg_deel_public__contract') }}
),

final as (
    select
        -- IDs
        t.transaction_id,
        t.profile_id,
        t.contract_id,
        i.invoice_id,
        i.invoice_oid,
        coalesce(i.team_id, c.team_id, c2.team_id) as team_id,
        t.advance_id,
        t.item_id,
        t.deel_card_tx_id,
        t.repayment_id,

        -- Strings
        t.transaction_type,
        t.currency,

        -- Numerics
        t.amount,

        -- Booleans
        t.pending,

        -- Dates

        -- Timestamps
        t.completed_at,
        t.created_at,
        t.updated_at,
        t.deleted_at,
        t._fivetran_synced

        -- Semi-structured data
    from
        transactions as t
        left join invoices as i
            on try_to_number(t.item_id) = i.invoice_id
        left join contracts as c
            on c.contract_id = i.contract_id
        left join contracts as c2
            on c2.contract_id = t.contract_id
)

select *
from final
