{{ config(
    materialized = "view",
    schema = "github",
    tags = ["github"]
) }}


select
    id as repository_id,
    name,
    full_name,
    description,
    fork,
    archived,
    homepage,
    language,
    default_branch,
    created_at,
    owner_id,
    private
from
    {{ source('github','repository') }}