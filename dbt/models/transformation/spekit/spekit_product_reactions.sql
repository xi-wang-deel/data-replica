{{ config({
    "schema": "spekit",
    "tags": ["daily"]
  })
}}

select
    pur.reaction_id,
    pur.reaction_date,
    pur.user_id,
    ss.spek_id,
    pur.reaction
from
  {{ source('spekit', 'product_usage_reactions') }} pur
  join {{ ref('spekit_speks') }} ss on ss.spek_name = pur.spek_name