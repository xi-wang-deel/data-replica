-- fact_invoice_line_items_source.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    unique_key = 'invoice_line_item_id',
    schema = 'ddd_invoices',
    tags = ['ddd'],
  )
}}

with final as (
    select
        -- IDs
        ili.line_item_id,
        ili.invoice_id,
        ili.report_id,
        ili.public_id,
        ili.refunded_line_item_id,
        dw.organization_id,

        -- Strings
        ili.type,
        ili.description,
        ili.original_currency,

        -- Booleans
        ili._fivetran_deleted as is_record_deleted,

        -- Numerics
        ili.total,
        ili.amount_refunded,

        -- Dates
        ili.created_at::date as created_date,
        ili.deleted_at::date as deleted_date

    from {{ ref('stg_deel_public__invoice_line_item') }} as ili
        left join {{ ref('dim_work_invoices_source') }} as dw
            on ili.invoice_id = dw.invoice_id
)

select *
from final
