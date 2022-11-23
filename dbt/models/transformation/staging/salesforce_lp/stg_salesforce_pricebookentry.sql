-- stg_salesforce_pricebookentry.sql

{{ config(materialized='view') }}

with source as (
    select * from {{ source('salesforce_lp', 'pricebookentry') }}
    )
select
    *
from
    source