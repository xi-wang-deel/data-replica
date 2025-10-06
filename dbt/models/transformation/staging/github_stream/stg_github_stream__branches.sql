-- stg_github_stream__branches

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
        name,
        prefix,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data

        -- Other
        target,
        branchprotectionrule,
        refupdaterule,
        repository

    from {{ source('github_stream', 'branches') }}
)

select *
from final
