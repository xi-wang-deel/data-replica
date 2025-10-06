-- dim_work_invoices_source.sql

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

most_recent_sequencing_books as ( -- sequencing books data for constructing document label id string
    select
        invoice_id,
        max(sequencing_book_index) as sequencing_book_index,
        max_by(year, sequencing_book_index) as year,
        max_by(output_prefix, sequencing_book_index) as output_prefix
    from {{ ref('stg_deel_public_stream__sequencingbooks') }}
    where prefix = 'INV'
    group by 1
),

payment_statements as ( -- Imports payment statements to get invoice_oid of root_invoice_id
    select
        invoice_id,
        invoice_public_id as payment_statement_oid
    from {{ ref('stg_deel_public_stream__invoice') }}
    where contract_id in (-223, -200)
),

-- imports child invoices which by definition excludes payment statements (contracts -223 & -200), refund statements (contract -218), and is not a credit note or credit statement (as filtered by type)
child_invoices as (
    select *
    from {{ ref('stg_deel_public_stream__invoice') }}
    where
        type not in ('CREDIT_NOTE', 'CREDIT_STATEMENT')
        and contract_id not in (-223, -200, -218)
),

credit_notes as (
    select
        root_invoice_id,
        refund_for
    from {{ ref('stg_deel_public__invoice') }}
    where type in ('CREDIT_NOTE', 'CREDIT_STATEMENT')
),

refund_statements as (
    select
        invoice_id_internal,
        amount_usd,
        payment_amount_usd,
        issued_date
    from {{ ref('dim_refund_statements_source') }}
),

refund_aggregations as (
    select
        child_invoices.invoice_id,

        count(distinct refund_statements.invoice_id_internal) as num_refunds_issued,

        sum(refund_statements.amount_usd) as total_refunded_amount_usd,

        min(refund_statements.issued_date) as first_refund_issued_date,
        max(refund_statements.issued_date) as last_refund_issued_date

    from refund_statements
        inner join credit_notes
            on refund_statements.invoice_id_internal = credit_notes.root_invoice_id
        left join child_invoices
            on credit_notes.refund_for = child_invoices.invoice_id
    where child_invoices.invoice_id is not null
    group by all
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
        i.invoice_public_id as invoice_id,
        i.invoice_id as invoice_id_internal,
        pays.payment_statement_oid as payment_statement_id,
        case
            when c.contract_oid is not null and c.contract_id > 0 then c.contract_oid
            when c.contract_oid is null then li.contract_id
            when c.contract_id < 0 then li.contract_id
        end as contract_id,
        c.deel_people_id as worker_deel_people_id,
        c.group_id,
        coalesce(orgs.organization_uuid, le.organization_uuid) as organization_id,
        recipient_entity.public_id as recipient_legal_entity_id,
        sender_entity.public_id as sender_legal_entity_id,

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
        i.amount::double as amount_local,
        round(i.fx_exchange_fee_local_currency, 2)::number(38, 6) as fx_exchange_fee_local_currency,
        iff(i.currency in ('USD', 'USDC'), 1, coalesce(i.invoice_local_currency_rate, fx.fx_rate))::number(38, 8) as conversion_rate,
        i.fee_credit_applied,
        i.fee,
        i.deel_fee,
        round((i.amount / conversion_rate), 2) as amount_usd,
        refunds.num_refunds_issued,
        round(refunds.total_refunded_amount_usd, 2) as total_refunded_amount_usd,
        refunds.first_refund_issued_date,
        refunds.last_refund_issued_date,

        -- Booleans
        i.is_paid,

        -- Dates
        i.due_date::date as due_date,
        i.issued_at::date as issued_date,
        i.paid_at::date as paid_date,
        i.charge_back::date as chargeback_date,
        i.cancelled_at::date as cancelled_date,
        i.deleted_at::date as deleted_date,

        i.user_rates

    from child_invoices as i
        left join organizations as orgs
            on i.organization_id = orgs.organization_id
        left join payment_statements as pays
            on i.root_invoice_id = pays.invoice_id
        left join {{ source('int_ddd_people', 'ddd_int_worker_contracts') }} as c
            on i.contract_id = c.contract_id
        left join legal_entities as le
            on coalesce(c.legal_entity_id_internal, i.recipient_legal_entity_id) = le.legal_entity_id
        left join most_recent_sequencing_books as books
            on i.invoice_id = books.invoice_id
        left join refund_aggregations as refunds
            on i.invoice_id = refunds.invoice_id
        left join conversion as fx
            on
                i.currency = fx.to_currency
                and coalesce(i.paid_at, i.updated_at)::date = fx.conversion_date
        left join line_items as li
            on i.invoice_public_id = li.invoice_id
        left join legal_entities as sender_entity
            on i.sender_legal_entity_id = sender_entity.legal_entity_id
        left join legal_entities as recipient_entity
            on i.recipient_legal_entity_id = recipient_entity.legal_entity_id
)

select *
from final
where
    organization_id is not null
    and invoice_id not in (
        '45se7Kbs7mRuHVoyyyFGT', '6fUMYWtLGdvu0SQBUVhow', 'A9M1x9HlPGs6VkLYsxNSx',
        'Z0VFn7TaE8cUl66vWue50', 'bI9GHCKMHpTLoyyGCOPc7', 'mmcXcAvoWSg-EMHlAfcpi'
    )
