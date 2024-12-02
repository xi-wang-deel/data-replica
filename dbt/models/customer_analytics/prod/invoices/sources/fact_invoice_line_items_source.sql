-- fact_invoice_line_items_source.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    unique_key = 'invoice_line_item_id',
    schema = 'ddd_invoices',
    tags = ['ddd', 'ddd_source'],
  )
}}

with final as (
    select
        -- IDs
        ili.line_item_id,
        inv.invoice_oid as invoice_id,
        ili.report_id,
        ili.public_id,
        ili.refunded_line_item_id,
        org.organization_uuid as organization_id,
        reports.contract_id,

        -- Strings
        ili.type,
        ili.description,

        -- Booleans
        ili._fivetran_deleted as is_record_deleted,

        -- Numerics
        ili.total,
        ili.amount_refunded,

        -- Dates
        ili.created_at::date as created_date,
        ili.deleted_at::date as deleted_date

    from {{ ref('stg_deel_public__invoice_line_item') }} as ili
        left join {{ ref('stg_deel_public__invoice') }} as inv
            on ili.invoice_id = inv.invoice_id
        left join {{ ref('stg_deel_public__organizations') }} as org
            on inv.organization_id = org.organization_id
        left join {{ ref('ddd_int_invoice_report_union') }} as reports
            on ili.report_id = reports.report_public_id

)

select *
from final
