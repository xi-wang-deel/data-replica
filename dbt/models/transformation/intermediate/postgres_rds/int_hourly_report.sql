-- int_hourly_report.sql

{{ config(
    materialized = 'table',
    schema = 'postgres_rds',
    tags = ['hourly']
) }}

with fx_rates as (
    select
        i.invoice_id,
        i.fx_rate
    from {{ ref('base_invoices') }} i
)

select

    -- Primary Key
    hr.hourly_report_id,

    -- Foreign Keys
    hr.contract_id,
    hr.invoice_id,
    hr.shield_source_invoice_id,
    hr.shield_source_contract_id,
    hr.reporter_profile_id,
    hr.reviewer_profile_id,
    hr.remover_profile_id,
    hr.deposit_id,
    hr.payment_cycle_id,
    hr.recurring_report_id,
    hr.invoice_report_category_id,
    hr.service_report_id,

    -- Strings
    hr.description,
    hr.status,
    hr.currency,
    hr.filename,
    hr.title,
    hr.review_reason,
    hr.type,
    hr.delete_reason,

    -- Numerics
    hr.bonus_amount,
    hr.amount,
    hr.total,
    hr.deel_commission,

    -- Booleans
    hr.is_confirmed,
    hr.was_amount_edited,

    -- Dates
    -- Timestamps
    hr.reported_at,
    hr.reviewed_at,
    hr.created_at,
    hr.deleted_at,

    -- Semi-structured data
    hr.accounting_integrations_data,

    -- Custom dimensions
    hr.total / coalesce(fx_rates.fx_rate, 1) as total_usd,
    hr.invoice_report_category_id is not null as is_custom_category

from
    {{ ref('stg_deel_public__hourly_report') }} hr
left join fx_rates on fx_rates.invoice_id = hr.invoice_id
