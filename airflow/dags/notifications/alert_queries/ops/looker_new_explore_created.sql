with documented_explores as (
    select
        explore_name,
        explore_label,
        explore_model
    from
        transformation.stg_google_sheets_deel.stg_google_sheets_deel__looker_explores_documentation --noqa
),

production_looker_explores as (
    select
        explore_name,
        explore_label,
        lower(model_name) as explore_model

    from transformation.stg_looker_deel.stg_looker_deel__model_explores

)

select p.*

from
    production_looker_explores as p
left join documented_explores as d
    on
        p.explore_model = d.explore_model
        and p.explore_name = d.explore_name
        and p.explore_label = d.explore_label
where d.explore_model is null
