--stg_salesforce_submission.sql

{{ config(materialized='view') }}

with source as (
    select * from {{ source('salesforce_lp', 'submission__c') }}
    )
select
    *
from
    source