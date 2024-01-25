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
    from {{ ref('base_invoices') }} as i
)

select

    -- IDs
    hr.hourly_report_id,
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
    hr.total / coalesce(fx_rates.fx_rate, 1) as total_usd,

    -- Booleans
    hr.is_confirmed,
    hr.was_amount_edited,
    hr.invoice_report_category_id is not null as is_custom_category,

    -- Dates

    -- Timestamps
    hr.reported_at,
    hr.reviewed_at,
    hr.created_at,
    hr.deleted_at,
    case
        when ec.employment_country in ('US', 'CA', 'MX', 'RU', 'PR', 'BY', 'UA')
            then to_timestamp_ntz(convert_timezone(ec.timezone, coalesce(hr.reviewed_at, hr.created_at)))
    end as eor_mid_month,

    -- Semi-structured data
    hr.accounting_integrations_data
from
    {{ ref('stg_deel_public__hourly_report') }} as hr
    left join {{ ref('int_eor_contracts') }} as ec
        on hr.contract_id = ec.contract_id
    left join fx_rates on hr.invoice_id = fx_rates.invoice_id
