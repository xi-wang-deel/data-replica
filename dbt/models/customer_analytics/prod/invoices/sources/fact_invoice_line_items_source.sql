-- fact_invoice_line_items_source

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    unique_key = 'invoice_line_item_id',
    schema = 'ddd_invoices',
    tags = ['ddd', 'ddd_source'],
    enabled = False
  )
}}

with conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate
    from {{ ref('ddd_daily_forex_rates') }}
),

organizations as (
    select
        organization_id,
        organization_uuid
    from {{ ref('stg_deel_public_stream__organizations') }}
),

legal_entities as (
    select
        le.legal_entity_id,
        le.organization_id,
        le.public_id,
        o.organization_uuid
    from {{ ref('stg_deel_public_stream__legalentities') }} as le
        left join organizations as o
            on le.organization_id = o.organization_id
),

final as (
    select
        -- IDs
        ili.line_item_id,
        inv.invoice_public_id as invoice_id,
        ili.report_id,
        ili.public_id,
        ili.refunded_line_item_id,
        coalesce(orgs.organization_uuid, le.organization_uuid) as organization_id,
        iff(reports.shield_worker_contract_id is not null, reports.shield_worker_contract_id, reports.contract_id) as contract_id,
        workers.deel_people_id,
        workers.legal_entity_id,
        workers.group_id,

        -- Strings
        inv.status as invoice_status,
        ili.type,
        ili.description,
        inv.currency as invoice_currency,
        iff(inv.currency in ('USD', 'USDC'), 1, coalesce(inv.invoice_local_currency_rate, fx.fx_rate))::number(38, 8) as invoice_conversion_rate,

        -- Numerics
        ili.total,
        ili.amount_refunded,
        (ili.total / invoice_conversion_rate)::number(38, 2) as total_usd,

        -- Dates
        ili.created_at::date as created_date

    from {{ ref('stg_deel_public_stream__invoice_line_item') }} as ili
        left join {{ ref('ddd_int_invoice_report_union') }} as reports
            on ili.report_id = reports.report_public_id
        left join {{ source('int_ddd_people', 'ddd_int_workers') }} as workers
            on reports.hris_profile_id = workers.hris_profile_id
        inner join {{ ref('stg_deel_public_stream__invoice') }} as inv
            on coalesce(ili.invoice_id, reports.invoice_id) = inv.invoice_id
        left join conversion as fx
            on
                inv.currency = fx.to_currency
                and coalesce(inv.paid_at, inv.updated_at)::date = fx.conversion_date
        left join organizations as orgs
            on inv.organization_id = orgs.organization_id
        left join legal_entities as le
            on inv.recipient_legal_entity_id = le.legal_entity_id


)

select *
from final
