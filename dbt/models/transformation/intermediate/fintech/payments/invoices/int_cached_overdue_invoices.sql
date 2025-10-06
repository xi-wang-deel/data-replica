-- int_cached_overdue_invoices

{{ config(
    materialized = 'incremental',
    transient = false,
    strategy = 'delete+insert',
    on_schema_change = 'sync_all_columns',
    unique_key = 'primary_key',
    schema = 'payments',
    tags = ['hourly'],
) }}

with overdue_invoices_history_incremental as (
    select
        invoice_id,
        shield_agreement_datum_id,
        currency,
        invoice_type,
        contract_type,
        product_category,
        invoice_category,
        amount_lc,
        amount_usd,
        days_overdue,
        net_x_days,
        created_at,
        updated_at,
        issued_at,
        due_date,
        _fivetran_synced

    from {{ ref('stg_deel_credit_control__cached_overdue_invoices') }}
    {% if is_incremental() %}
        where _fivetran_synced >= (select max(_fivetran_synced)::date from {{ this }})
    {% endif %}
),

-- Qualify is required to select the last record for the date because in source table we have snapshot for each 10 minutes
overdue_invoices_history_qualify as (
    select *
    from overdue_invoices_history_incremental
    qualify row_number() over (partition by invoice_id, date_trunc(day, created_at) order by created_at desc) = 1
),

child_invoices as (
    select *
    from {{ ref('int_child_invoices') }}
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['overdue_invoices.invoice_id', 'overdue_invoices.created_at::date']) }} as primary_key,
        overdue_invoices.invoice_id,
        child_invoices.organization_id,
        child_invoices.recipient_legal_entity_id,
        overdue_invoices.shield_agreement_datum_id,
        child_invoices.contract_id,

        -- Strings
        overdue_invoices.currency,
        overdue_invoices.invoice_type,
        overdue_invoices.contract_type,
        child_invoices.contract_type_main,
        overdue_invoices.product_category,
        iff(
            overdue_invoices.product_category = 'EOR' and overdue_invoices.invoice_category = 'WORK' and child_invoices.contract_type_main is null,
            'FEE',
            overdue_invoices.invoice_category
        ) as invoice_category,
        child_invoices.status,
        child_invoices.payment_method_type,
        child_invoices.admin_dash_link,

        -- Numerics
        overdue_invoices.amount_lc,
        overdue_invoices.amount_usd,
        overdue_invoices.days_overdue,
        overdue_invoices.net_x_days,

        -- Booleans
        iff(overdue_invoices.created_at::date = current_date and child_invoices.status != 'paid', true, false) as is_overdue_now,
        child_invoices.is_written_off,
        max(overdue_invoices.created_at) over (partition by overdue_invoices.invoice_id) = overdue_invoices.created_at as is_latest_invoice_state,

        -- Dates
        overdue_invoices.created_at::date as reporting_date,

        -- Timestamps
        overdue_invoices.updated_at,
        overdue_invoices.issued_at,
        overdue_invoices.due_date,
        child_invoices.money_received_at,
        child_invoices.payment_processed_at,
        child_invoices.paid_at,
        overdue_invoices._fivetran_synced
        -- Semi-structured data
    from overdue_invoices_history_qualify as overdue_invoices
        inner join child_invoices as child_invoices
            on overdue_invoices.invoice_id = child_invoices.invoice_id
)

select *
from final
