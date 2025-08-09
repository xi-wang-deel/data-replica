-- dim_credit_notes_source.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    unique_key = 'invoice_id',
    schema = 'ddd_invoices',
    tags = ['ddd', 'ddd_source'],
    enabled = False
  )
}}

with conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate
    from {{ ref('ddd_daily_forex_rates') }}
),

organizations as (
    select
        organization_id,
        organization_uuid
    from {{ ref('stg_deel_public__organizations') }}
),

legal_entities as (
    select
        le.legal_entity_id,
        le.organization_id,
        le.public_id,
        o.organization_uuid
    from {{ ref('stg_deel_public__legal_entities') }} as le
        left join organizations as o
            on le.organization_id = o.organization_id
),

most_recent_sequencing_books as ( -- sequencing books data for constructing document label id string
    select
        invoice_id,
        max(sequencing_book_index) as sequencing_book_index,
        max_by(year, sequencing_book_index) as year,
        max_by(output_prefix, sequencing_book_index) as output_prefix
    from {{ ref('stg_deel_public__sequencing_books') }}
    where prefix = 'CN'
    group by all
),

-- imports credit notes or credit statements which by definition is identified by type = ('CREDIT_NOTE', 'CREDIT_STATEMENT')
credit_notes as (
    select *
    from {{ ref('stg_deel_public__invoice') }}
    where type in ('CREDIT_NOTE', 'CREDIT_STATEMENT')
),

-- imports refund statements which by definition is identified by contract_id = -218. These are refunds on the client payment statement
refund_statements as (
    select
        invoice_id,
        invoice_oid as refund_statement_oid
    from {{ ref('stg_deel_public__invoice') }}
    where contract_id in (-218)
),

-- imports child invoices to get the oid to replace the id in refund_for_invoice_id
child_invoices as (
    select
        invoice_id,
        invoice_oid
    from {{ ref('stg_deel_public__invoice') }}
    where invoice_id in (select refund_for from credit_notes)
),

line_items as (
    select
        invoice_id,
        contract_id
    from {{ ref('fact_invoice_line_items_source') }}
    where contract_id is not null
    qualify row_number() over (partition by invoice_id order by created_date) = 1
),

final as (
    select
        -- IDs
        i.invoice_oid as invoice_id,
        i.invoice_id as invoice_id_internal,
        refunds.refund_statement_oid as refund_statement_id,
        case
            when c.contract_oid is not null and c.contract_id > 0 then c.contract_oid
            when c.contract_oid is null then li.contract_id
            when c.contract_id < 0 then li.contract_id
            else null
        end as contract_id,
        c.deel_people_id as worker_deel_people_id,
        coalesce(orgs.organization_uuid, recipient_entity.organization_uuid) as organization_id,
        recipient_entity.public_id as recipient_legal_entity_id,
        sender_entity.public_id as sender_legal_entity_id,
        child_inv.invoice_oid as refund_for_invoice_id,

        -- Strings
        books.output_prefix || '-' || books.year || '-' || books.sequencing_book_index as invoice_document,
        c.contract_type,
        c.contract_category,
        i.type,
        i.status,
        i.currency,
        i.payment_currency,
        i.description,
        i.cancellation_reason,

        -- Numerics
        i.amount as amount_local,
        i.fx_exchange_fee_local_currency,
        iff(i.currency in ('USD', 'USDC'), 1, coalesce(i.invoice_local_currency_rate, fx.fx_rate)) as conversion_rate,
        i.fee_credit_applied,
        i.fee,
        i.deel_fee,
        round(i.amount / conversion_rate, 2) as amount_usd,

        -- Booleans
        i.is_paid,
        i._fivetran_deleted as is_record_deleted,

        -- Dates
        i.due_date::date as due_date,
        i.issued_at::date as issued_date,
        i.paid_at::date as paid_date,
        i.charge_back::date as chargeback_date,
        i.cancelled_at::date as cancelled_date,
        i.deleted_at::date as deleted_date,

        -- Timestamps
        i._fivetran_synced as synced_at

    from credit_notes as i
        left join organizations as orgs
            on i.organization_id = orgs.organization_id
        left join refund_statements as refunds
            on i.root_invoice_id = refunds.invoice_id
        left join {{ source('int_ddd_people', 'ddd_int_worker_contracts') }} as c
            on i.contract_id = c.contract_id
        left join legal_entities as sender_entity
            on i.sender_legal_entity_id = sender_entity.legal_entity_id
        left join legal_entities as recipient_entity
            on i.recipient_legal_entity_id = recipient_entity.legal_entity_id
        left join most_recent_sequencing_books as books
            on i.invoice_id = books.invoice_id
        left join conversion as fx
            on
                i.currency = fx.to_currency
                and coalesce(i.paid_at, i.updated_at)::date = fx.conversion_date
        left join line_items as li
            on i.invoice_oid = li.invoice_id
        left join child_invoices as child_inv
            on i.refund_for = child_inv.invoice_id
)

select *
from final
where organization_id is not null
