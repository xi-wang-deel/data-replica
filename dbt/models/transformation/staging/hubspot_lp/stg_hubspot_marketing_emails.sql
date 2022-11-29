--stg_hubspot_marketing_emails.sql

{{ config(materialized='view') }}

with source as (
    select * from {{ source('hubspot_lp', 'marketing_email') }}
    )
select
    *
from
    source