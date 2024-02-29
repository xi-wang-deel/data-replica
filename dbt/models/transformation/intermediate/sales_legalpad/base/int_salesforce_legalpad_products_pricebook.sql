-- int_salesforce_legalpad_products_pricebook.sql

{{
  config(
    materialized = 'view',
    schema = 'sales_legalpad',
    unique_key = 'product_id',
    tags = ['legalpad']
  )
}}
-- is active filters were removed so that all products are taken into account, that way we can track data in the past when they were active
with pricebookentry as (
    select *
    from {{ ref('stg_salesforce_legalpad__pricebookentry') }}
),

pricebook as (
    select *
    from {{ ref('stg_salesforce_legalpad__pricebook2') }}
),

products as (
    select * from {{ ref('stg_salesforce_legalpad__product2') }}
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
        products.is_active as product_is_active,

        -- numerics
        pricebookentry.unit_price,

        -- dates
        pricebookentry.last_modified_date,
        products.last_modified_date as product_last_modified_date
    from
        pricebookentry
        left join pricebook
            on pricebookentry.pricebook_2_id = pricebook.pricebook_id
        left join products
            on pricebookentry.product_2_id = products.product_id
)

-- qualify is used to only get one line per case per product taking into account the last modified product

select *
from
    joins_t
where
    pricebook_is_active is not null
    and
    product_id is not null
qualify
    row_number() over (partition by product_id order by product_last_modified_date desc) = 1
