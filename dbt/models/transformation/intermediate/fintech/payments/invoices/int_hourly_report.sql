-- int_hourly_report.sql

{{ config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['hourly']
) }}

with invoices as (
    select
        invoice_id,
        paid_at,
        updated_at,
        currency,
        conversion_rate as invoice_fx_rate,
        currency_rates
    from {{ ref('int_child_invoices') }}

    union all

    select
        invoice_id,
        paid_at,
        updated_at,
        currency,
        conversion_rate as invoice_fx_rate,
        currency_rates
    from {{ ref('int_credit_notes') }}
),

invoices_fx as (
    select
        invoice_id,
        paid_at,
        updated_at,
        currency,
        invoice_fx_rate,
        currency_rates
    from invoices
),

conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate as forex_fx_rate
    from {{ ref('int_forex') }}
),

ic_mass_uploads as (
    select
        hi.hourly_report_id,
        coalesce(h.async_task_id::string, h.etl_job_id::string) as ic_mass_csv_upload_id -- both new and old csv uploads
    from {{ ref('stg_deel_public__mass_upload_history_items') }} as hi
        left join {{ ref('stg_deel_public__mass_upload_histories') }} as h
            on hi.mass_upload_history_id = h.mass_upload_history_id
)

select

    -- IDs
    hr.hourly_report_id,
    hr.hourly_report_uuid,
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
    hr.approval_request_id,
    ic_mass_uploads.ic_mass_csv_upload_id,

    -- Strings
    hr.description,
    hr.status,
    hr.currency,
    hr.filename,
    hr.title,
    hr.review_reason,
    hr.type,
    hr.delete_reason,
    ichr.source_type as ic_hourly_report_source_type,
    case
        when hr.reporter_profile_id = contract.contractor_profile_id then 'worker'
        when hr.reporter_profile_id = contract.client_profile_id then 'client'
        else 'other'
    end as reporter_type,

    -- Numerics
    hr.bonus_amount,
    hr.amount,
    hr.total,
    hr.deel_commission,
    -- when hourly report currency is same as invoice currency, or hourly report currency is null, use invoice fx rate
    -- otherwise get fx rate from invoice currency rates or daily conversion rates
    -- Note, invoice currency and hourly report currency SHOULD be the same, but sometimes they are not
    iff(
        i.invoice_fx_rate is not null and (i.currency = hr.currency or hr.currency is null),
        i.invoice_fx_rate,
        coalesce(i.currency_rates['rates'][hr.currency], c.forex_fx_rate, 1)::numeric(38, 8)
    ) as fx_rate,
    hr.total / fx_rate as total_usd,
    shield_au_taxes.prt_amount as shield_au_prt_amount,
    shield_au_taxes.super_amount as shield_au_super_amount,

    -- Booleans
    hr.is_confirmed,
    hr.was_amount_edited,
    hr.invoice_report_category_id is not null as is_custom_category,
    ichr.is_auto_approved as is_ic_auto_approved,

    -- Dates
    hr.service_period,

    -- Timestamps
    hr.reported_at,
    hr.reviewed_at,
    hr.created_at,
    hr.deleted_at,
    case
        when ec.country in ('US', 'CA', 'MX', 'RU', 'PR', 'BY', 'UA')
            then to_timestamp_ntz(convert_timezone(contract.timezone, coalesce(hr.reviewed_at, hr.created_at)))
    end as eor_mid_month,

    -- Semi-structured data
    hr.accounting_integrations_data
from
    {{ ref('stg_deel_public__hourly_report') }} as hr
    left join {{ ref('int_employment_terms') }} as ec
        on
            hr.contract_id = ec.contract_id
            and ec.is_active_employment_term
    left join {{ ref('stg_deel_public__contract') }} as contract
        on hr.contract_id = contract.contract_id
    left join invoices_fx as i
        on hr.invoice_id = i.invoice_id
    left join conversion as c
        on
            hr.currency = c.to_currency
            and coalesce(i.paid_at, i.updated_at)::date = c.conversion_date
    left join {{ ref('stg_deel_public__shield_au_taxes') }} as shield_au_taxes
        on hr.hourly_report_id = shield_au_taxes.hourly_report_id
    left join ic_mass_uploads
        on hr.hourly_report_id = ic_mass_uploads.hourly_report_id
    left join {{ ref('stg_deel_public__ic_hourly_report_details') }} as ichr
        on hr.hourly_report_id = ichr.hourly_report_id
