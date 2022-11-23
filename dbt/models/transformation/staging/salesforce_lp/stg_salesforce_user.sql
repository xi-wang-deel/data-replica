--stg_salesforce_user.sql

{{ config(materialized='view') }}

with source as (
    select * from {{ source('salesforce_lp', 'user') }}
    )
select
    *
from
    source