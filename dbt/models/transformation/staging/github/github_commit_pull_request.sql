{{ config(
    materialized = "view",
    schema = "github",
    tags = ["github"]
) }}


select
    commit_sha,
    pull_request_id
from
    {{ source('github','commit_pull_request') }}