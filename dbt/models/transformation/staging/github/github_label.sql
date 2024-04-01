{{ config(
    materialized = "view",
    schema = "github",
    tags = ["github"]
) }}

select
    id as label_id,
    name,
    url,
    color,
    description,
    is_default
from
    {{ source('github','label') }}
