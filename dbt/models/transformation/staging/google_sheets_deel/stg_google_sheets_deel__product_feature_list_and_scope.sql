-- stg_google_sheets_deel__product_feature_list_and_scope

{{
  config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs

        -- Strings
        engineering_manager,
        product_team,
        engineering_director,
        product_vertical,
        domain,
        product_manager,
        known_gaps_future_plans_upcoming_improvements_or_limitations,
        what_this_feature_is_not_about_bulleted_outofscope_items,
        description,
        dependencies_collaboration_points_systems_or_teams_relied_upon,
        product_feature_list,
        product_head,
        what_this_feature_is_about_bulleted_usecases,
        product_director,
        pod,

        -- Numerics
        _row,

        -- Booleans

        -- Dates

        -- Timestamps
        inserted_at

        -- Semi-structured data

        -- Other

    from {{ source('google_sheets_inhouse_ingestion', 'product_feature_list_and_scope') }}
)

select *
from final
