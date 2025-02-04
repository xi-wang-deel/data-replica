-- int_salesforce_legalpad_products_pricebook.sql

{{
  config(
    materialized = 'table',
    schema = 'mobility',
    unique_key = 'product_id',
    tags = ['legalpad']
  )
}}
-- is active filters were removed so that all products are taken into account, that way we can track data in the past when they were active
with pricebook as (
    select *
    from {{ ref('stg_salesforce_legalpad__pricebook2') }}
),

-- only a couple of pricebooks are actually used, they are given priority based on operations, to avoid duplicate values we limit by priority
pricebookentry as (
    select
        *,
        case
            when pricebook_2_id = '01s1U00000AZ5WzQAL' then 1
            when pricebook_2_id = '01s1U00000B1ubpQAB' then 2
            when pricebook_2_id = '01s7V000000af0iQAA' then 3
            else 4
        end as pricebook_priority
    from
        {{ ref('stg_salesforce_legalpad__pricebookentry') }}
    qualify
        row_number() over (partition by pricebook_entry_id order by pricebook_priority asc) = 1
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
        inner join pricebook
            on pricebookentry.pricebook_2_id = pricebook.pricebook_id
        inner join products
            on pricebookentry.product_2_id = products.product_id
),

-- qualify is used to only get one line per case per product taking into account the last modified product
final as (
    select *
    from
        joins_t
    where
        pricebook_is_active is not null
        and
        product_id is not null
    qualify
        row_number() over (partition by product_id order by product_last_modified_date desc) = 1
)

select *
from final
