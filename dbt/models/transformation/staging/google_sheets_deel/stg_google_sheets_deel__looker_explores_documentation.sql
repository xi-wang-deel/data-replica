-- stg_google_sheets_deel__looker_explores_documentation.sql

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['looker']
  )
}}

with final as (
    select

        -- Primary Key
        {{ dbt_utils.generate_surrogate_key(['explore_model', 'explore_name', 'explore_label']) }} as pk,


        -- IDs
        _row as row_id,

        -- Strings
        lower(explore_model) as explore_model,
        explore_name,
        explore_label,
        team_owner,
        --team_owner_slack_group_id,
        data_owner_email,
        --data_owner_slack_id,
        explore_wiki,
        description,
        -- use_case,
        business_owner_email,
        slack_channel,


        -- Numerics

        -- Booleans

        -- Timestamps
        inserted_at::timestamp_tz as _fivetran_synced

    -- Semi-structured Data


    from
        {{ source('google_sheets_inhouse_ingestion', 'looker_manual_explores_documentation_mapping') }}
)

select * from final
