--stg_salesforce_contact.sql

{{ config(materialized='view') }}

with source as (
    select * from {{ source('salesforce_lp', 'contact') }}
    where
        isdeleted = FALSE
    )
select
    *
from
    source