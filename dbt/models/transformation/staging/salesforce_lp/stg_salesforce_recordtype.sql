--stg_salesforce_recordtype.sql

{{ config(materialized='view') }}

with source as (
    select * from {{ source('salesforce_lp', 'recordtype') }}
    )
select
    *
from
    source