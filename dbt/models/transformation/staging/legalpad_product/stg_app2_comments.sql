--stg_app2_comments.sql

{{ config(materialized='view') }}

with source as (
    select * from {{ source('app2', 'comments_comment') }}
    )
select
    *
from
    source