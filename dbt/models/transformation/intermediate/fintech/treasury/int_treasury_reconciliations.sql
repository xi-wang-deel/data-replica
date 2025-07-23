-- int_treasury_reconciliations.sql

{{ config(
    materialized = 'table',
    unique_key = 'reconciliation_id',
    schema = 'fintech',
    tags = ['hourly']
) }}

with treasury_reconciliations as (
    select *
    from {{ ref('stg_deel_treasury__reconciliations') }}
),

treasury_users as (
    select *
    from {{ ref('stg_deel_treasury__users') }}
),

deel_platform_oid as (
    select *
    from {{ ref('stg_deel_treasury__deel_platform_oid') }}
),

final as (
    select
        -- IDs
        r.reconciliation_id,
        r.external_financial_account_id,
        r.receiver_id,
        receiver.reconciliation_id as sender_id, /*this field exist in the treasury page, but not in the raw data*/
        coalesce(r.receiver_id, sender_id) as return_id,
        r.deel_platform_id,
        dpo.deel_platform_oid,
        r.netsuite_journal_entry_id,
        r.payments_transaction_id,
        -- Strings
        u.email as reconciled_by,
        r.explanation,
        r.type,
        r.deel_platform_type,
        r.reconciliation_method,
        r.status,
        -- Numerics
        r.attachment_counter_party_amount,
        r.attachment_counter_party_currency,
        r.attachment_amount,
        r.attachment_fx_rate,
        r.attachment_currency,
        r.difference,
        -- Booleans
        r.is_reconciled,
        case
            when r.type in ('Inter-Account', 'Inter-Company') then true /*Intercompany transactions should include or receiver_id and sender_id to identify the pair*/
            when return_id is not null then false /*If has sender/receiver and it's not intercompany, the transaction is considered failed or returned*/
            else true
        end as is_processed,
        -- Dates
        -- Timestamps
        r.updated_at,
        r.created_at,
        r.reconciled_at
        -- Semi-structured data

    from treasury_reconciliations as r
        left join treasury_users as u
            on r.reconciled_by_id = u.user_id
        left join treasury_reconciliations as receiver
            on r.reconciliation_id = receiver.receiver_id
        left join deel_platform_oid as dpo
            on r.deel_platform_id = dpo.deel_platform_id
)

select *
from final
