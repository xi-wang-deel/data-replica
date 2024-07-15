-- stg_data_observability__looker_data_dictionary.sql

{{ config(
    materialized = 'view',
    schema = 'data_team',
    tags = ['hourly']
) }}

{% set dev_prefix = "'-- if dev -- dev_'" %}
{% set analytics_keyword = "' analytics.'" %}

with final as (
    select

        -- Primary Key
        {{ dbt_utils.generate_surrogate_key(['model_name', 'explore_name', 'name']) }} as pk,

        -- IDs


        -- Strings
        model_name,
        explore_name,
        original_view,
        view as view_name,
        coalesce(view_label, initcap(replace(view_name, '_', ' '))) as view_label,
        trim(
            replace(
                -- split the result at '-- if dev -- dev_' and take the part after it & splits the result to get the part before ' analytics.'
                split_part(
                    split_part(explore_sql_table_name, {{ analytics_keyword }}, 1),
                    {{ dev_prefix }}, 2
                ),
                -- remove newline characters if any
                char(10)
            )
        ) as snowflake_source_table,
        iff(category like '%dimension%', 'Dimension', 'Measure') as field_category,
        type as field_type,
        name as field_full_name,
        coalesce(split_part(dimension_group, '.', 2), split_part(name, '.', 2)) as field_name,
        concat(coalesce(original_view, view_name), '.', field_name) as field_original_full_name,
        description as field_description,
        label as field_full_label,
        label_short as field_short_label,
        case
            when field_type like 'date_%' then ''
            when field_type = 'yesno' then replace(field_short_label, ' (Yes / No)', '')
            else field_short_label
        end as macro_label_short, --custom dimension for create_lookml macro
        field_group_label,
        iff(field_type like 'date_%', replace(field_group_label, ' Date', ''), field_group_label) as macro_field_group_label, --custom dimension for create_lookml macro
        sql as field_sql,
        lookml_link,
        case
            when lookml_link like '%2Fbase%' then 'base'
            when lookml_link like '%2Frefined%' then 'refined'
            when lookml_link like '%2Fextended%' then 'extended'
            else 'uncategorized'
        end as field_lookml_layer,
        left(lookml_link, position('?line=' in lookml_link) - 1) as field_view_lookml_link,
        substr(
            lookml_link,
            position('%2Fviews%2F' in lookml_link) + length('%2Fviews%2F'),
            position('%2F' in substr(lookml_link, position('%2Fviews%2F' in lookml_link) + length('%2Fviews%2F'))) - 1
        ) as field_view_lookml_directory,


        -- Numerics
        coalesce(round(times_used, 0), 0) as num_times_historically_used,

        -- Booleans
        iff(hidden = 'True' and field_type != 'date_raw', true, false) as is_field_hidden, --fix & investigate why API request output has 'date_raw' always as hidden:yes
        iff(primary_key = 'True', true, false) as is_field_primary_key,

        -- Timestamps
        inserted_at as field_inserted_at,


        -- Semi-structured Data
        tags as field_tags


    from {{ source('data_observability', 'looker_data_dictionary') }}
)

select *
from final
