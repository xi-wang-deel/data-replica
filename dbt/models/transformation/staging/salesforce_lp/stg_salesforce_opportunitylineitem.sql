--stg_salesforce_opportunitylineitem.sql

{{ config(materialized='view') }}

with source as (
    select * from {{ source('salesforce', 'opportunitylineitem') }}
    )
select
    *
from
    source