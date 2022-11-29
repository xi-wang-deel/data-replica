--stg_hubspot_contact.sql

{{ config(materialized='view') }}

with source as (
    select * from {{ source('hubspot_lp', 'contact') }}
    )
select
    *
from
    source