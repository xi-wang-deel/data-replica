-- int_looker_model_explores_views_fields.sql

{{ config(
    materialized = 'table',
    schema = 'data_team',
    tags = ['hourly']
) }}

with looker_dictionary as (
    select *
    from {{ ref('stg_data_observability__looker_data_dictionary') }}
),

model_explores as (
    select *
    from {{ ref('stg_looker_deel__model_explores') }}
),

explore_joins as (
    select *
    from {{ ref('stg_data_observability__looker_model_explore_joins') }}
),


original_view_name as ( --gets explores views datapoints details that are missing in stg_looker_deel__model_explores
    select
        model_name,
        explore_name,
        view_name,
        --view_label,
        original_view as view_original_name
    from
        looker_dictionary
    group by 1, 2, 3, 4--, 5

),

model_explores_enriched as (--adds view details to source explore view
    select
        me.model_name,
        me.explore_name,
        me.explore_label,
        me.explore_description,
        me.is_explore_hidden,
        ov.view_name,
        ov.view_original_name--,
        --ov.view_label

    from
        model_explores as me
        left join original_view_name as ov
            on
                me.model_name = ov.model_name
                and me.explore_name = ov.explore_name
                and me.explore_name = ov.view_name
),

explore_joins_enriched as ( --create fields to make a  union afterwards
    select
        ej.model_name,
        ej.explore_name,
        me.explore_label,
        me.explore_description,
        me.is_explore_hidden,
        coalesce(ej.view_name, me.view_name) as view_name,
        coalesce(ej.view_original_name, ej.view_name) as view_original_name,
        --coalesce(ej.view_label, initcap(replace(coalesce(ej.view_name, me.view_name), '_', ' '))) as view_label,
        ej.relationship,
        ej.sql_on,
        ej.join_type,
        ej.filtered_fields

    from
        explore_joins as ej
        left join model_explores_enriched as me
            on
                ej.model_name = me.model_name
                and ej.explore_name = me.explore_name
),

unioned as ( --Union CTE

    select
        model_name,
        explore_name,
        explore_label,
        explore_description,
        is_explore_hidden,
        view_name,
        view_original_name,
        --view_label,
        'source' as view_category,
        'source_view' as relationship,
        null as sql_on,
        null as join_type,
        null as filtered_fields

    from model_explores_enriched

    union

    select
        model_name,
        explore_name,
        explore_label,
        explore_description,
        is_explore_hidden,
        view_name,
        view_original_name,
        --view_label,
        'join' as view_category,
        relationship,
        sql_on,
        join_type,
        filtered_fields

    from explore_joins_enriched

),

final as (
    select
        u.*,
        dd.* exclude (pk, model_name, explore_name, original_view, view_name)

    from
        unioned as u
        left join looker_dictionary as dd
            on
                u.model_name = dd.model_name
                and u.explore_name = dd.explore_name
                and u.view_name = dd.view_name
)

select
    {{ dbt_utils.generate_surrogate_key(['model_name', 'explore_name', 'view_original_name', 'view_name', 'view_label',
    'field_full_name']) }} as pk,
    *
from final
