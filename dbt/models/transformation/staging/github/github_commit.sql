{{ config(
    materialized = "view",
    schema = "github",
    tags = ["github"]
) }}


select
    sha,
    repository_id,
    committer_date,
    author_email,
    author_name,
    committer_email,
    committer_name,
    author_date,
    message
from
    {{ source('github','commit') }}