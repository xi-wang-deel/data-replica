-- int_deel_it_item_active_contracts

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with items as (

    select id as item_id
    from {{ ref('stg_deel_it_public__items') }}

),

/*
We want to know the current active contract for each item. We
get the latest assignment for each item where it in
an active status (with user or in delivery)
*/
assignments as (

    select
        item_id,
        contract_id,
        contract_type,
        status,
        created_at,
        row_number() over (
            partition by item_id
            order by created_at desc
        ) as idx_assignment_created_desc
    from {{ ref('int_deel_it_assignments') }}

),

active_assignments as (

    select
        item_id,
        contract_id,
        contract_type,
        true as is_on_active_contract,
        row_number() over (
            partition by item_id
            order by created_at desc
        ) as idx_active_assignment_created_desc
    from assignments
    where
        status in (
            'with_user',
            'delivery_with_courier',
            'delivery_pending'

        )

),

active_contracts as (

    select
        items.item_id,
        coalesce(active_assignments.is_on_active_contract, false) as is_on_active_contract,
        active_assignments.contract_id as latest_active_contract_id,
        active_assignments.contract_type as latest_active_contract_type,
        assignments.contract_id as latest_contract_id,
        assignments.contract_type as latest_contract_type
    from items
        left join active_assignments
            on
                items.item_id = active_assignments.item_id
                and active_assignments.idx_active_assignment_created_desc = 1
        left join assignments
            on
                items.item_id = assignments.item_id
                and assignments.idx_assignment_created_desc = 1

)

select * from active_contracts
