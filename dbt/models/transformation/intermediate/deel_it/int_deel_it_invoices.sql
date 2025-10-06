-- int_deel_it_invoices

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with raw_invoices as (

    select
        id,
        reference_id,
        hofy_subsidiary_id,
        organization_id,
        billing_entity_id,
        invoice_time,
        payment_terms,
        due_date,
        status,
        draft_at,
        open_at,
        processing_payment_at,
        paid_at,
        overdue_at,
        voided_at,
        is_credit_note,
        total_price_amount,
        total_price_currency as price_currency,
        amount_paid,
        two_amount_paid,
        two_payment_reference,
        two_invoice_type,
        two_recourse_amount,
        two_non_recourse_amount
    from {{ ref('stg_deel_it_public__invoices') }}
    where status != 'voided'

),

invoice_references as (

    select
        id,
        reference
    from {{ ref('stg_deel_it_public__invoice_references') }}

),

is_two_invoice as (

    select
        id,
        is_two_invoice
    from {{ ref('int_deel_it_two_invoices') }}

),

billing_entities as (

    select
        id,
        billing_entity_name,
        billing_address_id
    from {{ ref('stg_deel_it_public__billing_entities') }}

),

hofy_subsidiaries as (

    select
        id,
        hofy_subsidiary_name,
        alias,
        located_in
    from {{ ref('stg_deel_it_public__hofy_subsidiaries') }}

),

organizations as (

    select
        id,
        name as organization_name
    from {{ ref('stg_deel_it_public__organizations') }}

),

addresses as (

    select
        id,
        country
    from {{ ref('stg_deel_it_public__addresses') }}

),

countries as (

    select
        country_code,
        country_name,
        country_region as region,
        is_hofy_core_country as is_core
    from {{ ref('stg_seeds__core_countries_deel_it') }}

),

quarters as (

    select
        date_day,
        hofy_quarter_start_date,
        hofy_quarter_name,
        hofy_quarter_reverse_age_sequence
    from {{ ref('int_deel_it_calender') }}

),

fx_rates as (

    select
        apply_on,
        from_currency,
        to_currency,
        rate
    from {{ ref('int_deel_it_fx_spine') }}

),

final as (

    select
        raw_invoices.id,
        invoice_references.reference as invoice_reference,
        raw_invoices.organization_id,
        organizations.organization_name,
        raw_invoices.invoice_time,
        quarters.hofy_quarter_start_date,
        quarters.hofy_quarter_name,
        quarters.hofy_quarter_reverse_age_sequence,
        raw_invoices.payment_terms,
        case
            when raw_invoices.payment_terms = '14_days'
                then 14
            when raw_invoices.payment_terms = '30_days'
                then 30
            when raw_invoices.payment_terms = 'prepaid'
                then 0
        end as payment_terms_in_days,
        raw_invoices.due_date,
        raw_invoices.status,
        raw_invoices.is_credit_note,
        cast(raw_invoices.draft_at as date) as draft_on,
        cast(raw_invoices.open_at as date) as open_on,
        cast(raw_invoices.processing_payment_at as date) as processing_payment_on,
        cast(raw_invoices.paid_at as date) as paid_on,
        cast(raw_invoices.overdue_at as date) as overdue_on,
        cast(raw_invoices.voided_at as date) as voided_on,
        datediff('day', raw_invoices.invoice_time, current_date()) as age_in_days,
        datediff('month', raw_invoices.invoice_time, current_date()) as age_in_months,
        coalesce(
            greatest(0, datediff('day', raw_invoices.invoice_time, raw_invoices.paid_at)),
            null
        ) as days_to_receive_payment,
        greatest(
            0,
            datediff(
                'day',
                raw_invoices.due_date,
                (case
                    when raw_invoices.status = 'overdue'
                        then current_date()
                    when raw_invoices.status = 'paid'
                        then raw_invoices.paid_at
                end)
            )
        ) as days_overdue,
        case
            when datediff('day', raw_invoices.due_date, cast(raw_invoices.paid_at as date)) < 1
                then 'on time'
            when datediff('day', raw_invoices.due_date, cast(raw_invoices.paid_at as date)) <= 7
                then '1-7 days late'
            when datediff('day', raw_invoices.due_date, cast(raw_invoices.paid_at as date)) <= 30
                then '8-30 days late'
            when datediff('day', raw_invoices.due_date, cast(raw_invoices.paid_at as date)) <= 60
                then '31-60 days late'
            when datediff('day', raw_invoices.due_date, cast(raw_invoices.paid_at as date)) <= 90
                then '61-90 days late'
            when datediff('day', raw_invoices.due_date, cast(raw_invoices.paid_at as date)) > 90
                then '91+ days late'
        end as payment_timing,
        case
            when (raw_invoices.paid_at is null and raw_invoices.due_date < current_date)
                then true
            when raw_invoices.due_date < cast(raw_invoices.paid_at as date)
                then true
            else false
        end as was_paid_late,
        raw_invoices.price_currency,
        raw_invoices.total_price_amount,
        raw_invoices.amount_paid,
        raw_invoices.two_amount_paid,
        (
            raw_invoices.total_price_amount
            - (case
                when coalesce(raw_invoices.amount_paid, 0) = 0
                    then coalesce(raw_invoices.two_amount_paid, 0)
                else coalesce(raw_invoices.amount_paid, 0)
            end)
        ) as open_balance,
        fx_rates_to_gbp.rate as exchange_rate_from_local_currency_to_gbp,
        round(
            raw_invoices.total_price_amount
            * fx_rates_to_gbp.rate,
            2
        ) as total_price_amount_gbp,
        round(
            raw_invoices.amount_paid
            * fx_rates_to_gbp.rate,
            2
        ) as amount_paid_gbp,
        round(
            raw_invoices.two_amount_paid
            * fx_rates_to_gbp.rate,
            2
        ) as two_amount_paid_gbp,
        round(
            (
                raw_invoices.total_price_amount
                - (case
                    when coalesce(raw_invoices.amount_paid, 0) = 0
                        then coalesce(raw_invoices.two_amount_paid, 0)
                    else coalesce(raw_invoices.amount_paid, 0)
                end)
            )
            * fx_rates_to_gbp.rate,
            2
        ) as open_balance_gbp,
        is_two_invoice.is_two_invoice,
        raw_invoices.two_payment_reference,
        raw_invoices.hofy_subsidiary_id,
        hofy_subsidiaries.hofy_subsidiary_name,
        hofy_subsidiaries.alias as hofy_subsidiary_alias,
        raw_invoices.billing_entity_id,
        billing_entities.billing_entity_name,
        billing_countries.country_code as billing_entity_country_code,
        billing_countries.country_name as billing_entity_country_name,
        billing_countries.region as billing_entity_country_region,
        billing_countries.is_core as is_billing_entity_country_core,
        raw_invoices.two_invoice_type,
        raw_invoices.two_recourse_amount,
        raw_invoices.two_non_recourse_amount,
        case
            when is_two_invoice.is_two_invoice
                then 'two-' || coalesce(raw_invoices.two_invoice_type, 'null')
            else 'hofy'
        end as hofy_or_two_invoice_type
    from raw_invoices
        left join invoice_references
            on raw_invoices.reference_id = invoice_references.id
        left join organizations
            on raw_invoices.organization_id = organizations.id
        left join billing_entities
            on raw_invoices.billing_entity_id = billing_entities.id
        left join hofy_subsidiaries
            on raw_invoices.hofy_subsidiary_id = hofy_subsidiaries.id
        left join addresses as billing_addr
            on billing_entities.billing_address_id = billing_addr.id
        left join countries as billing_countries
            on billing_addr.country = billing_countries.country_code
        left join quarters
            on raw_invoices.invoice_time = quarters.date_day
        left join fx_rates as fx_rates_to_gbp
            on
                raw_invoices.invoice_time = fx_rates_to_gbp.apply_on
                and raw_invoices.price_currency = fx_rates_to_gbp.from_currency
                and fx_rates_to_gbp.to_currency = 'GBP'
        left join is_two_invoice
            on raw_invoices.id = is_two_invoice.id

)

select *
from final
