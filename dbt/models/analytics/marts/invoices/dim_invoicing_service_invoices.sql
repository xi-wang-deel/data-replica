-- dim_invoicing_service_invoices.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'invoices',
    tags = ['hourly', 'transform']
) }}

with final as (
    select
        -- IDs
        invoice_id,
        invoicing_service_invoice_id,

        -- Strings

        -- Numerics

        -- Booleans
        is_created_via_interface,
        is_issued_via_interface

        -- Dates

        -- Timestamps

        -- Semi-structured data
    from {{ ref('stg_deel_public__invoicing_service_invoices') }}
)

select *
from final
