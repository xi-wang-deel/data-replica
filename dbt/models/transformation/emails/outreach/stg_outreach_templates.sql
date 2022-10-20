{{ config(
    materialized = "table",
    schema = "emails",
    tags = ["daily", "emails"]
) }}

select
    tl.id as template_id,
    tl.type,
    tl.created_at,
    tl.name

from {{ source('outreach', 'template') }} tl
