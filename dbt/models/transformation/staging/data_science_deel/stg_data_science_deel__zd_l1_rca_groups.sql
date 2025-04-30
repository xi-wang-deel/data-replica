-- stg_data_science_deel__zd_l1_rca_groups.sql

{{ config(
    materialized = 'view',
    schema = 'data_science_deel',
    tags = ['ds_monthly']
) }}

with final as (
    select
        -- IDs
        ticket_id,
        group_id,

        -- strings
        country,
        link,
        group_summary as ai_rca_summary,
        domain_product_team_mapping,
        custom_root_cause_support,
        via_channel,

        -- numbers
        "GROUP" as analysis_group_number,

        -- booleans


        -- timestamps
        date_range_start,
        date_range_end,
        saved_at,
        created_at

    from {{ source('data_science', 'zd_l1_rca_groups') }}
)

select *
from final
