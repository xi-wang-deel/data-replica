-- stg_github_deel__github_commit_check_run

{{
  config(
    materialized = 'view',
    schema = 'github',
    tags = ['github']
  )
}}

with final as (
    select

        -- IDs
        id as check_run_id,
        app_id,
        check_suite_id,
        commit_sha,
        external_id,

        -- Strings
        name,
        status,
        conclusion,
        app_name,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        started_at,
        completed_at,
        _fivetran_synced

        -- Semi-structured data

    from {{ source('github','commit_check_run') }}
)

select * from final
