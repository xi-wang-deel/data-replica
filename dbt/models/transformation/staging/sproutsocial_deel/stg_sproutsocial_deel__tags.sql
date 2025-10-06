-- stg_sproutsocial_deel__tags.sql

{{ config(
    materialized = 'view',
    schema = 'sproutsocial_deel',
    tags = ['bi_daily']
) }}

with final as (
    select
        -- IDs
        tag_id__sprout_social as tag_id,
        groups__sprout_social as group_ids,

        -- Strings
        text__sprout_social as tag,
        lower(type__sprout_social) as tag_type,

        -- Booleans
        active__sprout_social as is_active,
        any_group__sprout_social as is_in_any_group
    from {{ source('sproutsocial', 'sproutsocial_tags') }}
)
select * from final
