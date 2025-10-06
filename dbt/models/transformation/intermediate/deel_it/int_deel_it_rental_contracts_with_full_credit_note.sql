-- int_deel_it_rental_contracts_with_full_credit_note

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with raw_rental_contracts as (

    select
        id,
        contract_id,
        price_currency,
        price_amount
    from {{ ref('stg_deel_it_public__rental_contracts') }}

),

initial_rental_terms as (

    select
        contract_id,
        initial_rental_term
    from {{ ref('int_deel_it_rental_contracts_initial_term') }}

),

rental_contracts as (

    select
        raw_rental_contracts.id,
        raw_rental_contracts.contract_id,
        raw_rental_contracts.price_currency,
        (
            raw_rental_contracts.price_amount
            * initial_rental_terms.initial_rental_term
        ) as price_total
    from raw_rental_contracts
        left join initial_rental_terms
            on raw_rental_contracts.contract_id = initial_rental_terms.contract_id

),

credit_notes as (

    select
        rental_contract_id,
        price_currency,
        price_amount * quantity as price_total
    from {{ ref('stg_deel_it_public__invoice_entries') }}
    where
        invoice_entry_type = 'credit_note'
        and deleted_at is null
        and is_invoiced = false

),

rentals_with_credit_cancels as (

    select
        rental_contracts.id as rental_contract_id,
        rental_contracts.contract_id,
        max(
            case
                when rental_contracts.price_total is null then false
                when credit_notes.price_total is null then false
                when rental_contracts.price_total = -credit_notes.price_total
                    then true
                else false
            end
        ) as has_full_credit_note
    from rental_contracts
        left join credit_notes
            on
                rental_contracts.id = credit_notes.rental_contract_id
                and rental_contracts.price_currency = credit_notes.price_currency
    group by
        rental_contracts.id,
        rental_contracts.contract_id

),

final as (

    select
        rental_contract_id,
        contract_id,
        has_full_credit_note,
        coalesce(
            lag(has_full_credit_note, 1) over (
                partition by contract_id
                order by rental_contract_id
            ),
            false
        ) as has_prior_chain_entry_full_credit_note
    from rentals_with_credit_cancels

)

select *
from final
