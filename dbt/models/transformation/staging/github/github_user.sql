{{ config(
    materialized = "view",
    schema = "github",
    tags = ["github"]
) }}


select
    id as user_id,
    login,
    type,
    site_admin,
    name,
    company,
    blog,
    location,
    hireable,
    bio,
    created_at,
    updated_at
from
    {{ source('github','user') }}