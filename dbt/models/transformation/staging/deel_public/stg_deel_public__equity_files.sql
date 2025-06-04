-- stg_deel_public__equity_files.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id,
        file_id,
        equity_id,
        equity_grant_id,

        -- Timestamps
        created_at,
        updated_at,
        deleted_at

    from {{ source('deel_public', 'equity_files') }}
    where
        _fivetran_deleted = false
        and id is not null
)

select *
from final
