--stg_salesforce_case.sql

{{ config(materialized='view') }}

with source as (
    select * from {{ source('salesforce_lp', 'case') }}
    )
select
    *
from
    source