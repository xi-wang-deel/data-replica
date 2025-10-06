-- int_deel_it_product_hardware_policies

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with raw_product_hardware_policies as (

    select
        id,
        product_id,
        hardware_policy_id
    from {{ ref('stg_deel_it_public__product_hardware_policies') }}

),

hardware_policies as (

    select
        id,
        name,
        organization_id
    from {{ ref('stg_deel_it_public__hardware_policies') }}

),

organizations as (

    select
        id,
        name
    from {{ ref('stg_deel_it_public__organizations') }}

),

products as (

    select
        id,
        name as product_name,
        tier as product_tier,
        brand as product_brand,
        category as product_category,
        is_refurbished
    from {{ ref('stg_deel_it_public__products') }}

),

product_category_hierarchy as (

    select
        product_category,
        parent_product_category
    from {{ ref('stg_deel_it_public__product_category_hierarchy') }}

),

product_hardware_policies as (

    select
        raw_product_hardware_policies.id,
        raw_product_hardware_policies.hardware_policy_id,
        hardware_policies.name as hardware_policy_name,
        hardware_policies.organization_id,
        organizations.name as organization_name,
        raw_product_hardware_policies.product_id,
        products.product_name,
        products.product_tier,
        products.product_brand,
        products.product_category,
        product_category_hierarchy.parent_product_category,
        products.is_refurbished
    from raw_product_hardware_policies
        left join hardware_policies
            on raw_product_hardware_policies.hardware_policy_id = hardware_policies.id
        left join organizations
            on hardware_policies.organization_id = organizations.id
        left join products
            on raw_product_hardware_policies.product_id = products.id
        left join product_category_hierarchy
            on products.product_category = product_category_hierarchy.product_category

),

final as (

    select
        -- ids
        id,
        hardware_policy_id,
        organization_id,
        product_id,

        -- strings
        hardware_policy_name,
        organization_name,
        product_name,
        product_tier,
        product_brand,
        product_category,
        parent_product_category,

        -- booleans
        is_refurbished

    from product_hardware_policies

)

select * from final
