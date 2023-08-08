-- stg_deel_cards__balances.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_cards',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as card_balance_id,
        ownerid as card_user_id,
        balance,
        holder,
        createdat as created_at,
        updatedat as updated_at,
        deletedat as deleted_at,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('deel_cards', 'balances') }}
    where
        _fivetran_deleted = false
        and deleted_at is null

)

select *
from final
