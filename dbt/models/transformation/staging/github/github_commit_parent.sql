{{ config(
    materialized = "view",
    schema = "github",
    tags = ["github"]
) }}


select
    commit_sha,
    parent_sha
from
    {{ source('github','commit_parent') }}