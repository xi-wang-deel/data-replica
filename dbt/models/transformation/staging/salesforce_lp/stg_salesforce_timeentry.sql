--stg_salesforce_timeentry.sql

{{ config(materialized='view') }}

with source as (
    select * from {{ source('salesforce_lp', 'time_entry_c') }}
    )
select
    *
from
    source