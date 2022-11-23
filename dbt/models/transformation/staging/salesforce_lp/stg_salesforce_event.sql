--stg_salesforce_event.sql

{{ config(materialized='view') }}

with source as (
    select * from {{ source('salesforce_lp', 'event') }}
    )
select
    *
from
    source