-- stg_seeds_team_feedback_categories

{{ config(
    materialized = 'view',
    schema = 'seeds',
    tags = ['daily']
) }}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['team', 'category']) }} as unique_key,
        team,
        category
    from {{ ref('team_feedback_categories') }}
)

select *
from final
