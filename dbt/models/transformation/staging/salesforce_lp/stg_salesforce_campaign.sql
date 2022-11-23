--stg_salesforce_campaign.sql

{{ config(materialized='view') }}

with source as (
    select * from {{ source('salesforce_lp', 'campaign') }}
    )
select
    *
from
    source