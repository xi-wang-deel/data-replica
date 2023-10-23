-- fact_paygroup_invoices.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'postgres_rds',
    tags = ['daily', 'transform']
) }}

with joined as (
    select
        -- IDs
        sequencing_books.output_prefix || '-'
        || sequencing_books.sequencing_book_index || '-'
        || sequencing_books.year as invoice_number,
        invoices.invoice_id,

        -- Strings
        bill_to_legal_entities.name as bill_to_legal_entity_name,
        bill_from_legal_entities.name as bill_from_legal_entity_name,
        service_reports.description,
        invoices.currency,
        tax.description as tax_type,
        service_reports.type as service_report_type,
        service_reports.period_id as service_period,
        invoices.status as invoice_status,

        -- Numerics
        service_reports.count as service_items_count,
        service_reports.amount as net_amount,
        tax.amount as invoice_tax_amount,
        service_reports.amount / sum(service_reports.amount) over (partition by invoices.invoice_id) * tax.amount as service_item_tax_amount,
        round(service_item_tax_amount / service_reports.amount, 3) as tax_rate,
        -- Booleans
        -- Dates

        -- Timestamps
        invoices.issued_at,
        invoices.due_date

        -- Semi-structured data

    from {{ ref('stg_deel_public__service_reports') }} as service_reports
        inner join {{ ref('stg_deel_public__invoice') }} as invoices
            on service_reports.invoice_id = invoices.invoice_id
        left join {{ ref('stg_deel_public__sequencing_books') }} as sequencing_books
            on
                invoices.invoice_id = sequencing_books.invoice_id
                and sequencing_books.prefix = 'INV'
        left join {{ ref('stg_deel_public__legal_entities') }} as bill_to_legal_entities
            on invoices.recipient_legal_entity_id = bill_to_legal_entities.legal_entity_id
        left join {{ ref('stg_deel_public__legal_entities') }} as bill_from_legal_entities
            on invoices.sender_legal_entity_id = bill_from_legal_entities.legal_entity_id
        left join {{ ref('stg_deel_public__service_reports') }} as tax
            on
                service_reports.invoice_id = tax.invoice_id
                and tax.type like 'tax_%'
    where
        invoices.type = 'PAYGROUP'
        and service_reports.type not like 'tax_%'
),

final as (
    select
        *,
        coalesce(round(sum(service_item_tax_amount)
            over (partition by invoice_id), 2) = invoice_tax_amount, true) as is_sum_of_line_items_tax_equals_total_tax
    from joined
)

select *
from final
