-- stg_deel_public__icps.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as icp_id,
        internal as is_internal,
        is_affiliate,
        name,
        created_at,
        updated_at,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('deel_public', 'icps') }}
    where
        _fivetran_deleted = false
)

select *
from final
