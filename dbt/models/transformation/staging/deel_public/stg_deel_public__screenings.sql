-- stg_deel_public__screenings.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as screening_id,
        updatedbyuserid as updated_by_user_id,
        entityid as entity_id,
        entitytype as entity_type,
        status,
        type,
        parameters,
        response,
        ismanual as is_manual_update,
        screeningat as screening_at,
        expiredat as expired_at,
        createdat as created_at,
        updatedat as updated_at,
        deletedat as deleted_at,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('deel_public', 'screenings') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final
