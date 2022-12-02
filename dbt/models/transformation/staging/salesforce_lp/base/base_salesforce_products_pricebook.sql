--base_salesforce_products_pricebook.sql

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
    ),
    pricebook as (
        select * from {{ ref('stg_legalpad_salesforce__pricebook2') }}
    ),
    products as (
        select * from {{ ref('stg_legalpad_salesforce__product2') }}
    ),
    joins_t as (
        select
            pricebookentry.ID,
            pricebookentry.NAME,
            products.NAME as PRODUCT_NAME,
            pricebookentry.ISACTIVE,
            pricebookentry.UNITPRICE,
            pricebookentry.PRODUCT2ID,
            products.ID as PRODUCT2ID_t,
            products.product_type__c as PRODUCT_TYPE,
            pricebookentry.pricebook2id,
            pricebook.id as PRICEBOOK2ID_t,
            pricebook.name as PRICEBOOK2_name,
            pricebook.isactive as PRICEBOOK2_ISACTIVE,
            pricebookentry.createddate
        from
            pricebookentry
        LEFT JOIN
        pricebook ON
        pricebook.ID = pricebookentry.pricebook2id
        LEFT JOIN
        products ON
        products.ID = pricebookentry.product2id
    )
    select
        *
    from
        joins_t
    ORDER BY
            ID