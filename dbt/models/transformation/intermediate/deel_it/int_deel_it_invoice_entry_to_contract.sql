-- int_deel_it_invoice_entry_to_contract

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with invoice_entries as (

    select
        id as invoice_entry_id,
        rental_contract_id,
        purchase_contract_id,
        contract_addon_id
    from {{ ref('stg_deel_it_public__invoice_entries') }}
    where
        deleted_at is null
        and is_quote = false
        and (
            rental_contract_id is not null
            or purchase_contract_id is not null
            or contract_addon_id is not null
        )

),

rental_to_contract as (

    select
        id as rental_contract_id,
        pending_on as ordered_on,
        contract_id,
        billing_to_address_id,
        payment_schema
    from {{ ref('stg_deel_it_public__rental_contracts') }}

),

purchase_to_contract as (

    select
        id as purchase_contract_id,
        pending_on as ordered_on,
        contract_id,
        billing_to_address_id,
        payment_schema
    from {{ ref('stg_deel_it_public__purchase_contracts') }}

),

addons as (

    select
        id as contract_addon_id,
        rental_contract_id,
        purchase_contract_id,
        ordered_on,
        payment_schema
    from {{ ref('int_deel_it_contract_addons') }}

),

addon_to_contract as (

    select
        addons.contract_addon_id,
        addons.payment_schema,
        addons.ordered_on,
        coalesce(
            rental_to_contract.contract_id,
            purchase_to_contract.contract_id
        ) as contract_id
    from addons
        left join rental_to_contract
            on addons.rental_contract_id = rental_to_contract.rental_contract_id
        left join purchase_to_contract
            on addons.purchase_contract_id = purchase_to_contract.purchase_contract_id

),

final as (

    select
        invoice_entries.invoice_entry_id,
        coalesce(
            rental_to_contract.contract_id,
            purchase_to_contract.contract_id,
            addon_to_contract.contract_id
        ) as contract_id,
        coalesce(
            addon_to_contract.payment_schema,
            rental_to_contract.payment_schema,
            purchase_to_contract.payment_schema,
            'invoiced'
        ) as payment_schema,
        coalesce(
            rental_to_contract.billing_to_address_id,
            purchase_to_contract.billing_to_address_id
        ) as billing_to_address_id,
        coalesce(
            addon_to_contract.ordered_on,
            rental_to_contract.ordered_on,
            purchase_to_contract.ordered_on
        ) as ordered_on
    from invoice_entries
        left join rental_to_contract
            on invoice_entries.rental_contract_id = rental_to_contract.rental_contract_id
        left join purchase_to_contract
            on invoice_entries.purchase_contract_id = purchase_to_contract.purchase_contract_id
        left join addon_to_contract
            on invoice_entries.contract_addon_id = addon_to_contract.contract_addon_id

)

select *
from final
