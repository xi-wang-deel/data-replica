-- stg_github_stream__repositories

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

        -- IDs
        id,

        -- Strings
        description,
        name,
        url,

        -- Numerics
        forkcount,
        stargazercount,

        -- Booleans
        isprivate,

        -- Dates

        -- Timestamps
        createdat,
        updatedat,

        -- Semi-structured data

        -- Other
        defaultbranchref,
        primarylanguage

    from {{ source('github_stream', 'repositories') }}
)

select *
from final
