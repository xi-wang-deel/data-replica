--stg_legalpad_product__gdrive_urls.sql

{{
  config(
    materialized = 'view',
    schema = 'legalpad_product',
    tags = ['hourly', 'legalpad']
  )
}}

with source as (
    select
        -- IDs
        ID as gdrive_url_id,
        CASE_ID as case_id,

        -- Strings
        NAME as folder_name,
        TOKEN as gdrive_token,

        -- Dates
        CREATED_AT as created_at,
        DELETED_AT as deleted_at,
        UPDATED_AT as updated_at,
        _fivetran_synced
    from {{ source('app2', 'google_drive_googledrivedirectories') }}
    where
        _fivetran_deleted = false
    )
select
    *
from
    source