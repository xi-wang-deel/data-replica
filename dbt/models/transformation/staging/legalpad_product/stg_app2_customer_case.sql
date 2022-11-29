--stg_app2_customer_case.sql

{{ config(materialized='view') }}

with source as (
    select * from {{ source('app2', 'questionnaire_customerform') }}
    )
select
    *
from
    source