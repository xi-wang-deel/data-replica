-- stg_github_stream__commits

{{
  config(
    materialized = 'view',
    schema = 'stg_github_stream',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        {{ dbt_utils.generate_surrogate_key(['ref', 'id']) }} as unique_key,
        -- IDs
        oid,
        id,

        -- Strings
        url,
        resourcepath,
        messageheadline,
        pusheddate,
        ref,
        messagebody,

        -- Numerics
        deletions,
        additions,
        changedfiles,

        -- Booleans

        -- Dates

        -- Timestamps
        committeddate,

        -- Semi-structured data

        -- Other
        committer,
        parents,
        repository,
        author

    from {{ source('github_stream', 'commits') }}
)

select *
from final
