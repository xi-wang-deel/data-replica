-- stg_salesforce_product2.sql

{{ config(materialized='view') }}

with source as (
    select * from {{ source('salesforce_lp', 'product2') }}
    )
select
    *
from
    source
