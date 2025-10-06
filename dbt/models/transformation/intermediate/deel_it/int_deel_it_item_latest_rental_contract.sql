-- int_deel_it_item_latest_rental_contract

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with assignments as (

    select
        item_id,
        rental_contract_id,
        row_number() over (
            partition by item_id
            order by created_at desc
        ) as reverse_item_assignment_seq
    from {{ ref('int_deel_it_assignments') }}
    where
        status != 'cancelled'
        and rental_contract_id is not null
        and item_id is not null

),

-- if it ends up in store and reuse, does the latest rental contract show as ended?
rental_contracts as (

    select
        id,
        status as rental_contract_status
    from {{ ref('int_deel_it_rental_contracts') }}

),

final as (

    select
        assignments.item_id,
        coalesce(rental_contracts.rental_contract_status = 'ended', false) as is_latest_rental_contract_ended
    from assignments
        inner join rental_contracts
            on assignments.rental_contract_id = rental_contracts.id
    where assignments.reverse_item_assignment_seq = 1

)

select * from final
