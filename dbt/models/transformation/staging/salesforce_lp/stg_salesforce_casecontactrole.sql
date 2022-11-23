--stg_salesforce_casecontactrole.sql

{{ config(materialized='view') }}

with source as (
    select * from {{ source('salesforce_lp', 'casecontactrole') }}
    )
select
    *
from
    source
