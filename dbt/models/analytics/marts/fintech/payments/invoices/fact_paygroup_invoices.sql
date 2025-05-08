-- fact_paygroup_invoices.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['daily', 'transform']
) }}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['invoices.invoice_id', 'service_reports.type', 'service_reports.servicereports_id']) }} as unique_key,
        sequencing_books.output_prefix || '-'
        || sequencing_books.sequencing_book_index || '-'
        || sequencing_books.year as invoice_number,
        invoices.invoice_id,
        invoices.recipient_legal_entity_id as bill_to_legal_entity_id,
        invoices.sender_legal_entity_id as bill_from_legal_entity_id,

        -- Strings
        bill_to_le.name as bill_to_legal_entity_name,
        bill_from_le.name as bill_from_legal_entity_name,
        service_reports.description,
        invoices.currency,
        service_reports.type as service_report_type,
        service_reports.period_id as service_period,
        invoices.status as invoice_status,

        -- Numerics
        service_reports.count as service_items_count,
        iff(service_reports.type not like 'tax_%', service_reports.amount, 0) as net_amount,
        iff(service_reports.type like 'tax_%', service_reports.amount, 0) as tax_amount,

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
        left join {{ ref('stg_deel_public__legal_entities') }} as bill_to_le
            on invoices.recipient_legal_entity_id = bill_to_le.legal_entity_id
        left join {{ ref('stg_deel_public__legal_entities') }} as bill_from_le
            on invoices.sender_legal_entity_id = bill_from_le.legal_entity_id
    where invoices.type = 'PAYGROUP'
)

select *
from final
