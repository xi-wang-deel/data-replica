--stg_app2_gdrive_urls.sql

{{ config(materialized='view') }}

with source as (
    select * from {{ source('app2', 'google_drive_googledrivedirectories') }}
    )
select
    *
from
    source