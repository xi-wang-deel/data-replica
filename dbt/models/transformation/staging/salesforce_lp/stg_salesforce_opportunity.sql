--stg_salesforce_opportunity.sql

{{ config(materialized='view') }}

with source as (
    select * from {{ source('salesforce_lp', 'opportunity') }}
    )
select
    *
from
    source