-- fact_paygroup_invoices.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'postgres_rds',
    tags = ['daily', 'transform']
) }}

with final as (
    select
        -- IDs
        sb.output_prefix || '-' || sb.sequencing_book_index || '-' || sb.year as invoice_number,
        i.invoice_id,

        -- Strings
        le.name as legal_entity_name,
        s.description,
        i.currency,
        st.description as tax_type,
        s.type as service_report_type,
        s.period_id as service_period,

        -- Numerics
        s.count as service_items_count,
        s.amount,

        -- Booleans
        -- Dates

        -- Timestamps
        i.issued_at,
        i.due_date

        -- Semi-structured data

    from {{ ref('stg_deel_public__service_reports') }} s
        inner join {{ ref('stg_deel_public__invoice') }} i
            on i.invoice_id = s.invoice_id
        left join {{ ref('stg_deel_public__sequencing_books') }} sb
            on sb.prefix = 'INV'
            and sb.invoice_id = i.invoice_id
        left join {{ ref('stg_deel_public__legal_entities') }} le
            on le.legal_entity_id = i.recipient_legal_entity_id
        left join {{ ref('stg_deel_public__service_reports') }} st
            on st.invoice_id = s.invoice_id
            and st.type like 'tax_%'
    where
        i.type = 'PAYGROUP'
        and s.type not like 'tax_%'
)

select *
from final