--stg_salesforce_account.sql

{{ config(materialized='view') }}

with source as (
    select * from {{ source('salesforce_lp', 'account') }}
    )
select
    *
from
    source