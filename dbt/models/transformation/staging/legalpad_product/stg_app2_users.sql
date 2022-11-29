--stg_app2_users.sql

{{ config(materialized='view') }}

with source as (
    select * from {{ source('app2', 'user_userprofile') }}
    )
select
    *
from
    source