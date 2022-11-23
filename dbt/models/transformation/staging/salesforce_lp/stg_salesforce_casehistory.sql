--stg_salesforce_casehistory.sql

{{ config(materialized='view') }}

with source as (
    select * from {{ source('salesforce_lp', 'casehistory') }}
    where
        isdeleted = FALSE
    )
select
    *
from
    source