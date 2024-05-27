-- stg_data_observability__looker_data_dictionary.sql

{{ config(
    materialized = 'view',
    schema = 'data_team',
    tags = ['hourly']
) }}

with final as (
    select

        -- Primary Key
        {{ dbt_utils.generate_surrogate_key(['model_name', 'explore_name', 'name']) }} as pk,

        -- IDs


        -- Strings
        model_name,
        explore_name,
        original_view,
        view_label,
        iff(category like '%dimension%', 'Dimension', 'Measure') as field_category,
        type as field_type,
        name as field_full_name,
        coalesce(split_part(dimension_group, '.', 2), split_part(name, '.', 2)) as field_name,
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

        -- Numerics
        times_used as num_times_used,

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
