-- stg_salesforce_pricebook2.sql

{{ config(materialized='view') }}

with source as (
    select * from {{ source('salesforce_lp', 'pricebook2') }}
    )
select
    *
from
    source