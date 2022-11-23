--stg_salesforce_opportunitycontactrole.sql

{{ config(materialized='view') }}

with source as (
    select * from {{ source('salesforce_lp', 'opportunitycontactrole') }}
    )
select
    *
from
    source
