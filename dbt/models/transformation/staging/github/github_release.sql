{{ config(
    materialized = "view",
    schema = "github",
    tags = ["github"]
) }}

select
    id as release_id,
    repository_id,
    body,
    created_at,
    draft,
    name,
    prerelease,
    published_at,
    tag_name,
    target_commitish,
    updated_at,
    author_id
from
    {{ source('github','release') }}
