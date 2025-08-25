-- stg_sentry__tag_detail_top_value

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
        {{ dbt_utils.generate_surrogate_key(['project_issue_id', 'name', 'key', 'tag_detail_key']) }} as pk,

        -- IDs
        project_issue_id,

        -- Strings
        name as tag_detail_top_value_name,
        key as tag_detail_top_value_key,
        tag_detail_key as tag_detail_top_value_tag_detail_key,
        value as tag_detail_top_value,

        -- Numerics
        index as tag_detail_top_value_index,
        count as tag_detail_top_value_count,

        -- Booleans
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        _fivetran_synced,
        first_seen as first_seen_at,
        last_seen as last_seen_at

        -- Semi-structured data

        -- Other

    from {{ source('sentry', 'tag_detail_top_value') }}
    where _fivetran_deleted = false
)

select *
from final
