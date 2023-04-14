{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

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
from {{ active_snapshot('deel_public__files_snapshot') }}