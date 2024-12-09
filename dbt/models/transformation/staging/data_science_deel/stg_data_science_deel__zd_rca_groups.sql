-- stg_data_science_deel__zd_rca_groups.sql

{{ config(
    materialized = 'view',
    schema = 'data_science_deel',
    tags = ['ds_monthly']
) }}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['ticket_id', 'group_id', 'group_summary', 'analysed_month', 'saved_at']) }} as unique_key,
        ticket_id,
        group_id,

        -- Strings
        "GROUP" as group_name,
        group_summary,

        -- Numbers

        -- Booleans

        -- Dates
        analysed_month,

        -- Timestamps
        saved_at

        -- Semi-structured

    from {{ source('data_science', 'zd_rca_groups') }}
    qualify row_number() over (partition by ticket_id, group_id, group_summary, analysed_month, saved_at order by saved_at desc) = 1
)

select *
from final
