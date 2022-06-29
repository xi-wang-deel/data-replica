{{ config({
    "schema": "spekit",
    "tags": ["daily", "spekit"]
  })
}}

select
    pur.reaction_id::number as reaction_id,
    pur.reaction_date::date as reaction_date,
    pur.user_id,
    ss.spek_id as spek_id,
    pur.reaction
from
  {{ source('spekit', 'product_usage_reactions') }} pur
  join {{ ref('spekit_speks') }} ss on ss.spek_name = pur.spek_name