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
        file_id,
        equity_id,

        -- Timestamps
        created_at,
        updated_at,
        deleted_at

    from {{ source('deel_public', 'equity_files') }}
    where
        _fivetran_deleted = false
)

select *
from final
qualify row_number() over (partition by file_id order by created_at desc) = 1
