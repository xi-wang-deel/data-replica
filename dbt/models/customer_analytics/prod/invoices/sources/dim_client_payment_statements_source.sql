-- dim_client_payment_statements_source.sql

{{
  config(
    materialized = 'incremental',
    transient = false,
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    unique_key = 'invoice_id',
    incremental_strategy = 'merge',
    schema = 'ddd_invoices',
    on_schema_change = 'sync_all_columns',
    tags = ['ddd', 'ddd_source'],
    post_hook = ['delete from {{this}} where deleted_date is not null or is_record_deleted = true'],
  )
}}

{%- if is_incremental() -%}
    {%- set date_query -%}
    select max(synced_at) from {{ this }} -- noqa
    {% endset %}

    {%- if execute -%}
        {%- set date_result = run_query(date_query) -%}
        {%- set max_date = date_result.columns[0].values()[0] -%}

        {{ log("Max Date: " ~ max_date, True) }} -- noqa
    {% endif %}
{% endif %}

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
    from {{ ref('stg_deel_public__organizations') }}
),

-- sequencing books data for constructing document label id string
most_recent_sequencing_books as (
    select
        invoice_id,
        max(sequencing_book_index) as sequencing_book_index,
        max_by(year, sequencing_book_index) as year,
        max_by(output_prefix, sequencing_book_index) as output_prefix
    from {{ ref('stg_deel_public__sequencing_books') }}
    where prefix = 'INV'
    group by 1
),

-- imports payment statements which by definition is identified by contract_id = -223 and -200
payment_statements as (
    select *
    from {{ ref('stg_deel_public__invoice') }}
    where contract_id in (-223, -200)
),

final as (
    select
        -- IDs
        i.invoice_oid as client_payment_statement_id,
        orgs.organization_uuid as organization_id,
        i.recipient_legal_entity_id,
        i.sender_legal_entity_id,

        -- Strings
        books.output_prefix || '-' || books.year || '-' || books.sequencing_book_index as invoice_document,
        i.type,
        i.status,
        i.currency,
        i.payment_currency,
        i.description,
        i.cancellation_reason,
        i.ref as deel_reference,

        -- Numerics
        i.amount as amount_local,
        i.fx_exchange_fee_local_currency,
        iff(i.currency in ('USD', 'USDC'), 1, coalesce(i.invoice_local_currency_rate, fx.fx_rate)) as conversion_rate,
        iff(i.payment_currency in ('USD', 'USDC'), 1, coalesce(i.invoice_payment_local_currency_rate, fx2.fx_rate))
            as payment_conversion_rate,
        i.fee_credit_applied,
        i.fee,
        i.deel_fee,
        round(i.amount / conversion_rate, 2) as amount_usd,

        -- Booleans
        i.is_paid,
        i._fivetran_deleted as is_record_deleted,

        -- Dates
        i.due_date::date as due_date,
        i.issued_at::date as issued_date,
        i.paid_at::date as paid_date,
        i.charge_back::date as chargeback_date,
        i.cancelled_at::date as cancelled_date,
        i.deleted_at::date as deleted_date,

        -- Timestamps
        i._fivetran_synced as synced_at

    from payment_statements as i
        left join organizations as orgs
            on i.organization_id = orgs.organization_id
        left join most_recent_sequencing_books as books
            on i.invoice_id = books.invoice_id
        left join conversion as fx
            on
                i.currency = fx.to_currency
                and coalesce(i.paid_at, i.updated_at)::date = fx.conversion_date
        left join conversion as fx2
            on
                i.payment_currency = fx2.to_currency
                and coalesce(i.paid_at, i.updated_at)::date = fx2.conversion_date
    {% if is_incremental() %}
    where i._fivetran_synced >= '{{ max_date }}' -- noqa
    {% endif %}

)

select * exclude (amount_local, fx_exchange_fee_local_currency, conversion_rate, payment_conversion_rate)
from final
