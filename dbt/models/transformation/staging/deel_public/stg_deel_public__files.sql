-- stg_deel_public__files.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as file_id,
        createdat as created_at,
        uploaderid as uploader_id,
        uploadertype as uploader_type,
        comment,
        contenttype as content_type,
        key,
        originalfilename as original_file_name,
        updatedat as updated_at,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('deel_public', 'files') }}
    where _fivetran_deleted = false
)

select *
from final
