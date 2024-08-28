with documented_explores as (
    select
        explore_name,
        explore_label,
        explore_model
    from
        transformation.stg_google_sheets_deel.stg_google_sheets_deel__looker_explores_documentation
),

production_looker_explores as (
    select
    lower(lookml_model_name) as explore_model,
    name as explore_name,
    label as explore_label

from
    raw.looker.lookml_model_explore
where _fivetran_deleted = false
)

select
    p.*

from
    production_looker_explores as p
    left join documented_explores as d
        on d.explore_model = p.explore_model
            and d.explore_name = p.explore_name
            and d.explore_label = p.explore_label
where d.explore_model is null
