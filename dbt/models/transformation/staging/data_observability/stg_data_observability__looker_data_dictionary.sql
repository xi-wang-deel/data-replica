-- stg_data_observability__looker_data_dictionary.sql

{{ config(
    materialized = 'view',
    schema = 'data_team',
    tags = ['hourly']
) }}

with snowflake_source_sql_table as (--CTE to map views with sql_table references missing in Looker API
    select
        view_name,
        split_part(split_part(sql_table_name, '-- if prod -- ', 2), ' ;;', 1) as snowflake_source_table
    from {{ source('api', 'looker_views_sql_table_mapping') }}
    -- raw.api.looker_views_sql_table_mapping table contains some duplicates so we need to filter them out
    qualify row_number() over (partition by view_name order by inserted_at desc) = 1
)

select

    -- Primary Key
    {{ dbt_utils.generate_surrogate_key(['dd.model_name', 'dd.explore_name', 'dd.name']) }} as pk,

    -- IDs


    -- Strings
    dd.model_name,
    dd.explore_name,
    dd.original_view,
    dd.view as view_name,
    coalesce(dd.view_label, initcap(replace(view_name, '_', ' '))) as view_label,
    st.snowflake_source_table,
    iff(dd.category like '%dimension%', 'Dimension', 'Measure') as field_category,
    dd.type as field_type,
    dd.name as field_full_name,
    coalesce(split_part(dd.dimension_group, '.', 2), split_part(dd.name, '.', 2)) as field_name,
    concat(coalesce(dd.original_view, view_name), '.', field_name) as field_original_full_name,
    dd.description as field_description,
    dd.label as field_full_label,
    dd.label_short as field_short_label,
    case
        when field_type like 'date_%' then ''
        when field_type = 'yesno' then replace(field_short_label, ' (Yes / No)', '')
        else field_short_label
    end as macro_label_short, --custom dimension for create_lookml macro
    dd.field_group_label,
    iff(field_type like 'date_%', replace(dd.field_group_label, ' Date', ''), dd.field_group_label) as macro_field_group_label, --custom dimension for create_lookml macro
    dd.sql as field_sql,
    dd.lookml_link,
    case
        when dd.lookml_link like '%2Fbase%' then 'base'
        when dd.lookml_link like '%2Frefined%' then 'refined'
        when dd.lookml_link like '%2Fextended%' then 'extended'
        else 'uncategorized'
    end as field_lookml_layer,
    left(dd.lookml_link, position('?line=' in dd.lookml_link) - 1) as field_view_lookml_link,
    substr(
        dd.lookml_link,
        position('%2Fviews%2F' in dd.lookml_link) + length('%2Fviews%2F'),
        position('%2F' in substr(dd.lookml_link, position('%2Fviews%2F' in dd.lookml_link) + length('%2Fviews%2F'))) - 1
    ) as field_view_lookml_directory,


    -- Numerics
    coalesce(round(dd.times_used, 0), 0) as num_times_historically_used,

    -- Booleans
    iff(dd.hidden = 'True' and field_type != 'date_raw', true, false) as is_field_hidden, --fix & investigate why API request output has 'date_raw' always as hidden:yes
    iff(dd.primary_key = 'True', true, false) as is_field_primary_key,

    -- Timestamps
    dd.inserted_at as field_inserted_at,


    -- Semi-structured Data
    dd.tags as field_tags


from
    {{ source('data_observability', 'looker_data_dictionary') }} as dd
    left join snowflake_source_sql_table as st
        on dd.original_view = st.view_name
