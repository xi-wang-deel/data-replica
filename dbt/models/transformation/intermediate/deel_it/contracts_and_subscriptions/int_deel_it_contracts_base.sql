-- int_deel_it_contracts_base

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with contracts as (
    select
        id as contract_id,
        organization_id,
        contract_type,
        main_item_id,
        rental_term,
        created_at,
        created_date
    from {{ ref('stg_deel_it_public__contracts') }}
),

organizations as (
    select
        id as organization_id,
        name as organization_name,
        status as organization_status
    from {{ ref('stg_deel_it_public__organizations') }}
),

items as (
    select
        id as item_id,
        assigned_user_id as user_id,
        variant_id
    from {{ ref('stg_deel_it_public__items') }}
),

variants as (
    select
        id as variant_id,
        product_name,
        product_brand,
        product_category,
        parent_product_category
    from {{ ref('int_deel_it_variants') }}
),

final as (
    select
        c.contract_id,
        c.organization_id,
        c.contract_type,
        c.main_item_id,
        c.rental_term,
        c.created_at,
        c.created_date,
        o.organization_name,
        o.organization_status,
        i.user_id,
        i.variant_id,
        v.product_name,
        v.product_brand,
        v.product_category,
        v.parent_product_category
    from contracts as c
        left join organizations as o
            on c.organization_id = o.organization_id
        left join items as i
            on c.main_item_id = i.item_id
        left join variants as v
            on i.variant_id = v.variant_id
)

select * from final
