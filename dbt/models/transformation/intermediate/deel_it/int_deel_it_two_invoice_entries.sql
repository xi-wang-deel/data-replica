-- int_deel_it_two_invoice_entries

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with invoice_entries as (

    select
        id,
        invoice_id,
        is_invoiced,
        rental_contract_id,
        purchase_contract_id
    from {{ ref('stg_deel_it_public__invoice_entries') }}
    where
        deleted_at is null
        and is_quote = false
        and is_invoiced = true

),

is_two_invoice as (

    select
        id,
        is_two_invoice
    from {{ ref('int_deel_it_two_invoices') }}

),

rental_contracts as (

    select distinct
        id,
        contract_id
    from {{ ref('stg_deel_it_public__rental_contracts') }}

),

purchase_contracts as (

    select distinct
        id,
        contract_id
    from {{ ref('stg_deel_it_public__purchase_contracts') }}

),

invoice_entries_enriched as (

    select
        invoice_entries.id as invoice_entry_id,
        invoice_entries.invoice_id,
        coalesce(
            purchase_contracts.contract_id,
            rental_contracts.contract_id
        ) as contract_id,
        is_two_invoice.is_two_invoice
    from invoice_entries
        left join is_two_invoice
            on invoice_entries.invoice_id = is_two_invoice.id
        left join rental_contracts
            on invoice_entries.rental_contract_id = rental_contracts.id
        left join purchase_contracts
            on invoice_entries.purchase_contract_id = purchase_contracts.id

),

contracts_ever_invoiced_by_two as (

    select
        contract_id,
        max(is_two_invoice) as was_ever_two_invoice
    from invoice_entries_enriched
    where contract_id is not null
    group by contract_id

),

two_invoice_entries as (

    select
        invoice_entries_enriched.invoice_entry_id,
        invoice_entries_enriched.is_two_invoice,
        coalesce(
            invoice_entries_enriched.contract_id is not null
            and contracts_ever_invoiced_by_two.contract_id in (
                select ever_invoiced.contract_id
                from contracts_ever_invoiced_by_two as ever_invoiced
                where ever_invoiced.was_ever_two_invoice
            ),
            false
        ) as contract_was_ever_invoiced_to_two
    from invoice_entries_enriched
        left join contracts_ever_invoiced_by_two
            on invoice_entries_enriched.contract_id = contracts_ever_invoiced_by_two.contract_id

),

final as (

    select
        two_invoice_entries.invoice_entry_id,
        coalesce(two_invoice_entries.is_two_invoice, two_invoice_entries.contract_was_ever_invoiced_to_two) as is_or_could_be_two_invoice
    from two_invoice_entries

)

select *
from final
