{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select 
    cb.id,
    ownerid as cards_user_id,
    cu.contractor_id,
    balance,
    holder,
    createdat as created_at,
    updatedat as updated_at,
    deletedat as deleted_at,
    _fivetran_deleted as fivetran_deleted_at,
    _fivetran_synced as _fivetran_synced_at
from 
    {{ source('postgres_rds_cards', 'balances') }} cb
    -- filter PROD cards only
    join {{ ref('cards_users') }} cu
        on cu.id = cb.ownerid
where cb.deletedat is null
