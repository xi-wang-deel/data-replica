{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select 
       cc.id,
       cc.UserId as card_user_id,
       cc.type,
       cc.blocked as is_blocked,
       cc.active as is_active,
       cc.expiration,
       cc.createdAt as created_at,
       cc.updatedAt as updated_at,
       cc.terminationDate as termination_date,
       cc.externalid as external_id
from 
    {{ source('postgres_rds_cards', 'cards') }} cc
    -- filter PROD cards only
    join {{ ref('cards_users') }} cu
        on cu.id = cc.UserId
where cc.deletedAt is null
