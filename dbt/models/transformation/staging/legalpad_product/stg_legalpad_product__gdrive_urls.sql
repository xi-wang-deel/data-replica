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
        -- ids
        id as gdrive_url_id,
        case_id as case_id,

        -- strings
        name as folder_name,
        token as gdrive_token,

        -- dates
        created_at as created_at,
        deleted_at as deleted_at,
        updated_at as updated_at,
        _fivetran_synced
    from {{ source('app2', 'google_drive_googledrivedirectories') }}
    where
        _fivetran_deleted = false
    )

select *
from source