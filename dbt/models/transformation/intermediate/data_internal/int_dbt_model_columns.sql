-- int_dbt_model_columns.sql

{{ config(
    materialized = 'table',
    schema = 'data_internal',
    tags = ['dbt_manifest']
) }}

/*
This is a temporary table for flattening column information from the manifest.
Data platform is investigating additional column level parsing.
 */

with dbt_model_columns as (
    select
        n.node_id,
        n.node_name,
        f.key as column_name,
        nullif(f.value:description::string, '') as description
    from
        {{ ref('stg_dbt_manifest_deel__nodes') }} as n,
        lateral flatten(input => n.columns) as f
    where f.key is not null
),

column_tests as (
    select
        child_node_id,
        node_id,

        -- extract test_name_cleaned: remove the test prefix and the random alphanumeric suffix
        split_part(replace(child_node_id, 'test.snowflake.', ''), '.', 1) as test_name_cleaned,

        -- get unique and not_null test types
        case
            when test_name_cleaned ilike 'not_null%'
                then left(test_name_cleaned, 8)
            when test_name_cleaned ilike 'unique%'
                then left(test_name_cleaned, 6)
        end as test_type_cleaned,

        -- extract column_name_cleaned: get the part of the test_name after the model name and before the hash
        case
            when test_type_cleaned = 'not_null'
                then
                    regexp_replace(
                        split_part(child_node_id, '.', 3),
                        '^[^_]+_[^_]+_' || split_part(node_id, '.', 3) || '_',
                        ''
                    )
            when test_type_cleaned = 'unique'
                then
                    regexp_replace(
                        split_part(child_node_id, '.', 3),
                        '^[^_]+_' || split_part(node_id, '.', 3) || '_',
                        ''
                    )
        end as column_name_cleaned

    from {{ ref('stg_dbt_manifest_deel__child_map') }}
    where
        left(child_node_id, 4) = 'test'
        and test_type_cleaned in ('unique', 'not_null')
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['dmc.node_id', 'dmc.column_name']) }} as unique_key,
        dmc.node_id,

        -- Strings
        dmc.node_name,
        dmc.column_name,
        dmc.description,

        -- Numbers

        -- Booleans
        coalesce(boolor_agg(ct.test_type_cleaned = 'unique'), false) as has_unique_test,
        coalesce(boolor_agg(ct.test_type_cleaned = 'not_null'), false) as has_not_null_test,
        coalesce(has_unique_test = true and has_not_null_test = true, false) as is_primary_key_tested,
        true as is_column_defined,
        coalesce(dmc.description is not null, false) as is_column_described,

        -- Timestamps

        -- Semi-structured data
        nullif(listagg(ct.test_name_cleaned, ', '), '') as column_tests,
        nullif(listagg(ct.test_type_cleaned, ', '), '') as column_test_type

    from dbt_model_columns as dmc
        left join column_tests as ct
            on
                dmc.node_id = ct.node_id
                and dmc.column_name = ct.column_name_cleaned
    group by all
)

select *
from final
