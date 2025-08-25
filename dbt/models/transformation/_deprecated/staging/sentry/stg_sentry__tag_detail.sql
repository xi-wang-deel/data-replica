-- stg_sentry__tag_detail

{{
  config(
    materialized = 'view',
    schema = 'sentry',
    tags = ['daily'],
    enabled = false
  )
}}

with final as (
    select
        -- Primary Key
        {{ dbt_utils.generate_surrogate_key(['project_issue_id', 'name', 'key']) }} as pk,

        -- IDs
        project_issue_id,

        -- Strings
        name as tag_detail_name,
        key as tag_detail_key,

        -- Numerics
        total_values as tag_detail_total_values,

        -- Booleans
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('sentry', 'tag_detail') }}
    where _fivetran_deleted = false
)

select *
from final
