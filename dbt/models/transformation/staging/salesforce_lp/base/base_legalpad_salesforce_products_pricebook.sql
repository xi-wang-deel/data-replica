-- base_legalpad_salesforce_products_pricebook.sql

{{
  config(
    materialized = 'view',
    schema = 'salesforce_legalpad',
    tags = ['hourly', 'legalpad']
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
            -- IDs
            products.product_id,
            pricebookentry.pricebook_entry_id,
            pricebookentry.PRODUCT_2_ID,
            pricebookentry.pricebook_2_id,
            pricebook.pricebook_id,

            -- Strings
            pricebookentry.NAME,
            products.NAME as PRODUCT_NAME,
            products.product_type_c as PRODUCT_TYPE,
            pricebook.name as PRICEBOOK_2_name,

            -- Booleans
            pricebookentry.IS_ACTIVE,
            pricebook.is_active as PRICEBOOK_IS_ACTIVE,

            -- Numerics
            pricebookentry.UNIT_PRICE,

            -- Dates
            pricebookentry.last_modified_date
        from
            pricebookentry
        LEFT JOIN
        pricebook ON
        pricebook.pricebook_id = pricebookentry.pricebook_2_id
        LEFT JOIN
        products ON
        products.product_id = pricebookentry.product_2_id
    )
    select
        *
    from
        joins_t
    where pricebook_is_active IS NOT NULL and product_id IS NOT NULL
    ORDER BY
        product_id