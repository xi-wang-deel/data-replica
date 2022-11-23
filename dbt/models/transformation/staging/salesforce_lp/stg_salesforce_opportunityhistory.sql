--stg_salesforce_opportunityhistory.sql

{{ config(materialized='view') }}

with source as (
    select * from {{ source('salesforce_lp', 'opportunityhistory') }}
    )
select
    *
from
    source