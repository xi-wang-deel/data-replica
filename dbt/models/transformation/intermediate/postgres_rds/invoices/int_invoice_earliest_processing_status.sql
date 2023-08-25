-- int_invoice_earliest_processing_status.sql

{{ config(
    materialized = 'incremental',
    schema = 'postgres_rds',
    tags = ['hourly', 'invoices']
) }}

with final as (
    -- this CTE checks the snapshot for invoices to show the first record for an invoice in the processing status
    select
        invoice_id,
        status,
        min(dbt_valid_from)::timestamp_ntz as updated_at,
        current_timestamp as inserted_at
    from {{ ref('invoices_snapshot') }}
    where true
    {% if is_incremental() %}
        and invoice_id not in (select distinct invoice_id from {{ this }})
    {% endif %}
        and status = 'processing'
        and deleted_at is null
        and _fivetran_deleted = false
    group by 1,2
)

select *
from final
