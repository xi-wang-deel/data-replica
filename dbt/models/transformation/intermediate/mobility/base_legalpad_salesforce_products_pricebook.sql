-- base_legalpad_salesforce_products_pricebook.sql

{{
  config(
    materialized = 'view',
    schema = 'mobility',
    unique_key = 'product_id',
    tags = ['legalpad']
  )
}}

with
    pricebookentry as (
        select * from {{ ref('stg_legalpad_salesforce__pricebookentry') }}
        where is_active = true
    ),

    pricebook as (
        select * from {{ ref('stg_legalpad_salesforce__pricebook2') }}
        where is_active = true
    ),

    products as (
        select * from {{ ref('stg_legalpad_salesforce__product2') }}
        where is_active = true
    ),

    joins_t as (
        select
            -- ids
            products.product_id,
            pricebookentry.pricebook_entry_id,
            pricebookentry.product_2_id,
            pricebookentry.pricebook_2_id,
            pricebook.pricebook_id,

            -- strings
            pricebookentry.name,
            products.name as product_name,
            products.product_type_c as product_type,
            pricebook.name as pricebook_2_name,

            -- booleans
            pricebookentry.is_active,
            pricebook.is_active as pricebook_is_active,

            -- numerics
            pricebookentry.unit_price,

            -- dates
            pricebookentry.last_modified_date
        from
            pricebookentry
        left join
        pricebook on
        pricebook.pricebook_id = pricebookentry.pricebook_2_id
        left join
        products on
        products.product_id = pricebookentry.product_2_id
    )

    select *
    from joins_t
    where pricebook_is_active is not null and product_id is not null
    order by product_id