-- report_invoice_ledger_source

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    unique_key = '',
    schema = 'ddd_invoices',
    tags = ['ddd', 'ddd_source'],
    enabled = False
  )
}}

with fx_exchange_fee as ( -- We extract the FX Exchange fee from the child invoice
    select
        null as line_item_id,
        payment_statement_id,
        invoice_id,
        contract_id,
        'FX_EXCHANGE_FEE_LOCAL_CURRENCY' as line_item_type,
        null as line_item_description,
        fx_exchange_fee_local_currency as line_item_total,
        iff(payment_currency = 'USD', fx_exchange_fee_local_currency, null) as line_item_total_usd
    from {{ ref('dim_work_invoices_source') }} as inv
    where true
        and fx_exchange_fee_local_currency > 0
),

invoice_line_items as ( -- Getting all line items from fact table
    select
        li.line_item_id,
        li.report_id,
        inv.payment_statement_id,
        null as refund_for_invoice_id,
        li.invoice_id,
        li.contract_id,
        li.type as line_item_type,
        li.description as line_item_description,
        li.total as line_item_total,
        li.total_usd as line_item_total_usd,
        row_number() over (partition by li.invoice_id order by li.total_usd desc nulls last) as rn
    from {{ ref('fact_invoice_line_items_source') }} as li
        left join {{ ref('dim_work_invoices_source') }} as inv
            on li.invoice_id = inv.invoice_id
),

refund_line_items as ( -- Getting all invoice line items that relate back to a credit note (ie the refunds)
    select
        li.line_item_id,
        li.report_id,
        cn.refund_statement_id,
        cn.refund_for_invoice_id,
        li.invoice_id,
        li.contract_id,
        li.type as line_item_type,
        li.description as line_item_description,
        li.total as line_item_total,
        li.total_usd as line_item_total_usd
    from {{ ref('fact_invoice_line_items_source') }} as li
        inner join {{ ref('dim_credit_notes_source') }} as cn
            on li.invoice_id = cn.invoice_id
),

fee_credits as ( -- Fetching the fee credit applied at payment statement grain, and denormalizes it into a line item record
    select
        payment_statement_id,
        'FEE_CREDIT_APPLIED' as line_item_type,
        fee_credit_applied as line_item_total,
        iff(payment_currency = 'USD', fee_credit_applied, null) as line_item_total_usd
    from {{ ref('dim_client_payment_statements_source') }}
    where true
        and fee_credit_applied > 0
),

all_line_items as ( -- We join the FX exchange fee into the line item object and add the FX exchange fee to largest line item on the respective child invoice. This is a bit of a workaround, but consistent I think
    select
        li.line_item_id,
        li.report_id,
        li.payment_statement_id,
        li.refund_for_invoice_id,
        li.invoice_id,
        li.contract_id,
        li.line_item_type,
        li.line_item_description,
        li.line_item_total,
        li.line_item_total_usd + coalesce(fx.line_item_total_usd, 0) as line_item_total_usd
    from invoice_line_items as li
        left join fx_exchange_fee as fx
            on
                fx.invoice_id = li.invoice_id
                and li.rn = 1

    union all

    select *
    from refund_line_items
),

child_invoices as ( -- Getting all child invoices, and joining in payment_statement info, all line items, fee credits, and worker contracts
    select
        -- IDs
        items.line_item_id,
        items.report_id,
        ps.payment_statement_id as statement_id,
        coalesce(ps.organization_id, inv.organization_id) as organization_id,
        ps.invoice_document as statement_document_identifier,
        inv.invoice_id,
        inv.invoice_document as invoice_document_identifier,
        null as refund_for_invoice_id,
        inv.recipient_legal_entity_id,
        contracts.deel_people_id,
        coalesce(items.contract_id, inv.contract_id) as contract_id,

        ps.issued_date,
        ps.payment_received_date,
        inv.currency as invoice_currency,
        ps.payment_currency,
        inv.type as invoice_type,
        inv.status as invoice_status,
        inv.amount_usd as invoice_amount_usd,

        -- Line Item Fields
        items.line_item_type,
        items.line_item_description,
        items.line_item_total,
        items.line_item_total_usd

    from {{ ref('dim_work_invoices_source') }} as inv
        left join {{ ref('dim_client_payment_statements_source') }} as ps
            on ps.payment_statement_id = inv.payment_statement_id
        left join all_line_items as items
            on
                inv.invoice_id = items.invoice_id
                and items.refund_for_invoice_id is null
        left join fee_credits as credits
            on ps.payment_statement_id = credits.payment_statement_id
        left join {{ source('ddd_people', 'dim_worker_contracts_source') }} as contracts
            on coalesce(items.contract_id, inv.contract_id) = contracts.contract_id
    where true
        and items.line_item_type is not null
        and inv.status in ('paid', 'processing')
),

credit_notes as ( -- Selecting all credit notes, this is like selecting all child invoices, as its the credit side of the relationship
    select
        items.line_item_id,
        items.report_id,
        dc.refund_statement_id as statement_id,
        coalesce(rs.organization_id, dc.organization_id) as organization_id,
        rs.invoice_document as statement_document_identifier,
        dc.invoice_id,
        dc.invoice_document as invoice_document_identifier,
        dc.refund_for_invoice_id,
        dc.recipient_legal_entity_id,
        contracts.deel_people_id,
        coalesce(items.contract_id, dc.contract_id) as contract_id,

        dc.issued_date,
        null as payment_received_date,
        dc.currency as invoice_currency,
        dc.payment_currency,
        dc.type as invoice_type,
        dc.status as invoice_status,
        dc.amount_usd as invoice_amount_usd,

        -- Line Item Fields
        items.line_item_type,
        items.line_item_description,
        items.line_item_total,
        items.line_item_total_usd

    from {{ ref('dim_credit_notes_source') }} as dc
        left join {{ ref('dim_refund_statements_source') }} as rs
            on dc.refund_statement_id = rs.refund_statement_id
        left join all_line_items as items
            on
                dc.invoice_id = items.invoice_id
                and items.refund_for_invoice_id is not null

        left join {{ source('ddd_people', 'dim_worker_contracts_source') }} as contracts
            on coalesce(items.contract_id, dc.contract_id) = contracts.contract_id
),

combine_objects as (
    select *
    from child_invoices

    union all

    select *
    from credit_notes
),

final as ( -- Filter out internal shield records
    select
        {{ dbt_utils.generate_surrogate_key(['cob.line_item_id', 'cob.invoice_id']) }} as unique_key,
        cob.*
    from combine_objects as cob
        left join {{ source('ddd_people', 'dim_worker_contracts_source') }} as wc
            on cob.contract_id = wc.contract_id
    where
        not (
            wc.contract_category = 'contractor_of_record'
            and cob.recipient_legal_entity_id = '0ff9c9ed-d576-4b12-b11d-bc17c130424f'
        )
)

select *
from final
