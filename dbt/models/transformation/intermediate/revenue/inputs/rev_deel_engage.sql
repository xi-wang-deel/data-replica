-- rev_deel_engage
{{
  config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
) }}

with service_reports as (
    select
        servicereports_id as report_id,
        travel_insurance_id,
        invoice_id,
        case
            when type in ('engage_monthly_subscription_fee', 'engage_plugins_subscription_fee') then 'plugins'
            when type in ('engage_zavvy_legacy_subscription_fee', 'engage_hr_suite_subscription_fee') then 'deel_engage'
        end as revenue_product,
        amount

    from {{ ref('stg_deel_public__service_reports') }}
    where
        type in (
            'engage_monthly_subscription_fee', 'engage_plugins_subscription_fee',
            'engage_zavvy_legacy_subscription_fee', 'engage_hr_suite_subscription_fee'
        )
        and status in ('pending', 'preprocessing', 'processing', 'paid', 'open')
),

invoices as (
    select
        invoice_id,
        invoice_oid,
        root_invoice_id,
        description as invoice_description,
        transaction_id,
        profile_id,
        organization_id,
        paid_at,
        team_id,
        issued_at,
        status,
        currency_rates
    from {{ ref('stg_deel_public__invoice') }}
    where
        status in ('pending', 'preprocessing', 'processing', 'paid', 'open')
        and contract_id in (-236, -233)
        and type in ('PAYMENT', 'ENGAGE_PLUGINS')
),

transactions as (
    select
        transaction_id,
        transaction_type,
        item_id
    from {{ ref('stg_deel_public__transactions') }}
    where
        transaction_type = 'pay_out'
        or transaction_type is null
    -- deduplicate items as they are used in the join condition below (e.g. 24152371 is present twice)
    qualify row_number() over (partition by item_id order by transaction_id) = 1
),

deel_engage as (
    select
        sr.report_id,
        coalesce(tr.transaction_id, inv.transaction_id) as transaction_id,
        inv.invoice_id,
        inv.invoice_oid,
        inv.root_invoice_id,
        inv.invoice_description,
        null as contract_id,
        null as contract_oid,
        null as contract_type,
        inv.profile_id,
        inv.team_id,
        inv.organization_id,
        inv.paid_at,
        inv.issued_at,
        inv.status,
        'USD' as currency, --service reports just works in USD
        sr.revenue_product,
        sr.amount

    from
        service_reports as sr
        inner join invoices as inv
            on sr.invoice_id = inv.invoice_id
        left join transactions as tr
            on try_to_number(tr.item_id) = inv.invoice_id
        left join {{ ref('stg_deel_public__teams') }} as te
            on inv.team_id = te.team_id
),

final as (
    select
        de.report_id,
        de.transaction_id,
        de.invoice_id,
        de.invoice_oid,
        de.root_invoice_id,
        de.contract_id,
        de.contract_type,
        de.contract_oid,
        de.invoice_description,
        de.profile_id,
        de.team_id,
        de.organization_id,
        de.paid_at,
        de.issued_at,
        de.status,
        de.currency,
        1 as fx_rate,
        de.revenue_product,
        de.amount,
        de.amount as amount_usd
    from
        deel_engage as de
)

select *
from final
