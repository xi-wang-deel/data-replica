-- dim_work_invoices_source.sql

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

legal_entities as (
    select
        le.legal_entity_id,
        le.organization_id,
        o.organization_uuid
    from {{ ref('stg_deel_public__legal_entities') }} as le
        left join organizations as o
            on le.organization_id = o.organization_id
),

most_recent_sequencing_books as ( -- sequencing books data for constructing document label id string
    select
        invoice_id,
        max(sequencing_book_index) as sequencing_book_index,
        max_by(year, sequencing_book_index) as year,
        max_by(output_prefix, sequencing_book_index) as output_prefix
    from {{ ref('stg_deel_public__sequencing_books') }}
    where prefix = 'INV'
    group by 1
),


payment_statements as ( -- Imports payment statements to get invoice_oid of root_invoice_id
    select
        invoice_id,
        invoice_oid as payment_statement_oid
    from {{ ref('stg_deel_public__invoice') }}
    where contract_id in (-223, -200)
),

-- imports child invoices which by definition excludes payment statements (contracts -223 & -200), refund statements (contract -218), and is not a credit note or credit statement (as filtered by type)
child_invoices as (
    select *
    from {{ ref('stg_deel_public__invoice') }}
    where
        type not in ('CREDIT_NOTE', 'CREDIT_STATEMENT', 'PAYMENT_PROCESSING_FEE')
        and contract_id not in (-223, -200, -218)
),

credit_notes as (
    select
        root_invoice_id,
        refund_for
    from {{ ref('stg_deel_public__invoice') }}
    where type in ('CREDIT_NOTE', 'CREDIT_STATEMENT')
),

refund_statements as (
    select
        invoice_id,
        amount_usd,
        payment_amount_usd,
        issued_at::date as issued_date
    from {{ ref('dim_refund_statements_source') }}
    where contract_id in (-218)
),

refund_aggregations as (
    select
        child_invoices.invoice_id,

        count(distinct refund_statements.invoice_id) as num_refunds_issued,

        sum(refund_statements.amount_usd) as total_refunded_amount_usd,

        min(refund_statements.issued_date) as first_refund_issued_date,
        max(refund_statements.issued_date) as last_refund_issued_date

    from refund_statements
        inner join credit_notes
            on refund_statements.invoice_id = credit_notes.root_invoice_id
        left join child_invoices
            on credit_notes.refund_for = child_invoices.invoice_id
    where child_invoices.invoice_id is not null
    group by all
),

line_items as (
    select
        invoice_id,
        contract_id
    from {{ ref('fact_invoice_line_items_source') }}
    where contract_id is not null
    qualify row_number() over (partition by invoice_id order by created_date) = 1
),

final as (
    select
        -- IDs
        i.invoice_oid as invoice_id,
        i.invoice_id as invoice_id_internal,
        pays.payment_statement_oid as payment_statement_id,
        case
            when c.contract_oid is not null and c.contract_id > 0 then c.contract_oid
            when c.contract_oid is null then li.contract_id
            when c.contract_id < 0 then li.contract_id
            else null
        end as contract_id,
        c.deel_people_id as worker_deel_people_id,
        coalesce(orgs.organization_uuid, le.organization_uuid) as organization_id,
        i.recipient_legal_entity_id,
        i.sender_legal_entity_id,

        -- Strings
        books.output_prefix || '-' || books.year || '-' || books.sequencing_book_index as invoice_document,
        c.contract_type,
        c.contract_category,
        i.type,
        i.status,
        i.currency,
        i.payment_currency,
        i.description,
        i.cancellation_reason,

        -- Numerics
        i.amount as amount_local,
        i.fx_exchange_fee_local_currency,
        iff(i.currency in ('USD', 'USDC'), 1, coalesce(i.invoice_local_currency_rate, fx.fx_rate)) as conversion_rate,
        i.fee_credit_applied,
        i.fee,
        i.deel_fee,
        round(i.amount / conversion_rate, 2) as amount_usd,
        refunds.num_refunds_issued,
        refunds.total_refunded_amount_usd,
        refunds.first_refund_issued_date,
        refunds.last_refund_issued_date,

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

    from child_invoices as i
        left join organizations as orgs
            on i.organization_id = orgs.organization_id
        left join payment_statements as pays
            on i.root_invoice_id = pays.invoice_id
        left join {{ ref('ddd_int_worker_contracts') }} as c
            on i.contract_id = c.contract_id
        left join legal_entities as le
            on c.client_legal_entity_id = le.legal_entity_id
        left join most_recent_sequencing_books as books
            on i.invoice_id = books.invoice_id
        left join refund_aggregations as refunds
            on i.invoice_id = refunds.invoice_id
        left join conversion as fx
            on
                i.currency = fx.to_currency
                and coalesce(i.paid_at, i.updated_at)::date = fx.conversion_date
        left join line_items as li
            on i.invoice_oid = li.invoice_id
    {% if is_incremental() %}
    where i._fivetran_synced >= '{{ max_date }}' -- noqa
    {% endif %}

)

select * exclude (amount_local, fx_exchange_fee_local_currency, conversion_rate)
from final
where invoice_id not in ('45se7Kbs7mRuHVoyyyFGT', '6fUMYWtLGdvu0SQBUVhow', 'A9M1x9HlPGs6VkLYsxNSx',
                         'Z0VFn7TaE8cUl66vWue50', 'bI9GHCKMHpTLoyyGCOPc7', 'mmcXcAvoWSg-EMHlAfcpi')
