-- stg_looker_deel__user_role.sql

{{
  config(
    materialized = 'view',
    schema = 'looker_deel',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['user_id' , 'role_id']) }} as unique_key,
        user_id,
        role_id,

        -- Timestamps
        _fivetran_synced
    from {{ source('looker', 'user_role') }}
    where _fivetran_deleted = false
)

select *
from final
