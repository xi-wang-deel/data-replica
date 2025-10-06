-- int_invoice_status_history.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    schema = 'fintech',
    tags = ['hourly', 'invoices']
) }}

with first_processing_status as (
    -- this CTE checks the snapshot for invoices to show the first record for an invoice in the processing status
    select
        invoice_id,
        status,
        {{ dbt_utils.generate_surrogate_key(['invoice_id', 'status']) }} as unique_key,
        cast(min(dbt_valid_from) as timestamp_ntz) as updated_at,
        current_timestamp as inserted_at
    from {{ ref('deel_public__invoice_snapshot') }}
    where true
    {% if is_incremental() %}
        and unique_key not in (select distinct unique_key from {{ this }})
    {% endif %}
        and status = 'processing'
        and deleted_at is null
        and _fivetran_deleted = false
    group by 1, 2, 3
),

first_pending_status as (
    select
        invoice_id,
        status,
        {{ dbt_utils.generate_surrogate_key(['invoice_id', 'status']) }} as unique_key,
        cast(min(dbt_valid_from) as timestamp_ntz) as updated_at,
        current_timestamp as inserted_at
    from {{ ref('deel_public__invoice_snapshot') }}
    where true
    {% if is_incremental() %}
        and unique_key not in (select distinct unique_key from {{ this }})
    {% endif %}
        and status = 'pending'
        and deleted_at is null
        and _fivetran_deleted = false
    group by 1, 2, 3
),

first_frontend_pending_status as (
    select
        invoice_id,
        'frontend_pending' as status_temp, -- custom naming a status as per logic to filter for frontend alerting
        {{ dbt_utils.generate_surrogate_key(['invoice_id', 'status_temp']) }} as unique_key,
        cast(min(dbt_valid_from) as timestamp_ntz) as updated_at, -- custom field to mirror client platform behavior - used in CS invoice_report_base model
        current_timestamp as inserted_at
    from {{ ref('deel_public__invoice_snapshot') }}
    where true
    {% if is_incremental() %}
        and unique_key not in (select distinct unique_key from {{ this }})
    {% endif %}
        and status = 'pending'
        and shield_shielded_status = 'pending'
        and contract_id > 0
        and amount > 0
        and status in ('processing', 'pending')
        and deleted_at is null
        and _fivetran_deleted = false
    group by 1, 2, 3
),

final as (
    select *
    from first_processing_status

    union all

    select *
    from first_pending_status

    union all

    select *
    from first_frontend_pending_status
)

select *
from final
