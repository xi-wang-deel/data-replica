-- dim_client_payment_statements_source.sql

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
    from {{ ref('stg_deel_public_stream__organizations') }}
),

legal_entities as (
    select
        le.legal_entity_id,
        le.organization_id,
        le.public_id,
        o.organization_uuid
    from {{ ref('stg_deel_public_stream__legalentities') }} as le
        left join organizations as o
            on le.organization_id = o.organization_id
),

-- sequencing books data for constructing document label id string
most_recent_sequencing_books as (
    select
        invoice_id,
        max(sequencing_book_index) as sequencing_book_index,
        max_by(year, sequencing_book_index) as year,
        max_by(output_prefix, sequencing_book_index) as output_prefix
    from {{ ref('stg_deel_public_stream__sequencingbooks') }}
    where prefix = 'PQ'
    group by 1
),

-- imports payment statements which by definition is identified by contract_id = -223 and -200
payment_statements as (
    select *
    from {{ ref('stg_deel_public_stream__invoice') }}
    where contract_id in (-223, -200)
),

final as (
    select
        -- IDs
        i.invoice_public_id as payment_statement_id,
        i.invoice_id as invoice_id_internal,
        coalesce(orgs.organization_uuid, recipient_entity.organization_uuid) as organization_id,
        recipient_entity.public_id as recipient_legal_entity_id,
        sender_entity.public_id as sender_legal_entity_id,

        -- Strings
        books.output_prefix || '-' || books.year || '-' || books.sequencing_book_index as invoice_document,
        i.type,
        i.status,
        i.currency,
        i.payment_currency,
        i.description,
        i.cancellation_reason,
        i.ref as deel_reference,

        -- Numerics
        i.amount as amount_local,
        i.fx_exchange_fee_local_currency,
        iff(i.currency in ('USD', 'USDC'), 1, coalesce(i.invoice_local_currency_rate, fx.fx_rate)) as conversion_rate,
        iff(i.payment_currency in ('USD', 'USDC'), 1, coalesce(i.invoice_payment_local_currency_rate, fx2.fx_rate))
            as payment_conversion_rate,
        i.fee_credit_applied,
        i.fee,
        i.deel_fee,
        round(i.amount / conversion_rate, 2) as amount_usd,

        -- Booleans
        i.is_paid,

        -- Dates
        i.due_date::date as due_date,
        i.issued_at::date as issued_date,
        i.paid_at::date as paid_date,
        i.charge_back::date as chargeback_date,
        i.cancelled_at::date as cancelled_date,
        i.money_received_at::date as payment_received_date,
        i.processed_at::date as processed_date,

        -- Timestamps
        i.flow_published_at as synced_at

    from payment_statements as i
        left join organizations as orgs
            on i.organization_id = orgs.organization_id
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
        left join conversion as fx2
            on
                i.payment_currency = fx2.to_currency
                and coalesce(i.paid_at, i.updated_at)::date = fx2.conversion_date
)

select * exclude (amount_local, fx_exchange_fee_local_currency, conversion_rate, payment_conversion_rate)
from final
where organization_id is not null
