-- int_dbt_model_columns.sql

{{ config(
    materialized = 'table',
    schema = 'data_internal',
    tags = ['dbt_manifest']
) }}

/*
This is a temporary table for flattening column information from the manifest.
We also add snowflake columns that are not present in the manifest data.
Data platform is investigating additional column level parsing.
 */

with dbt_model_columns as (
    select
        n.node_id,
        n.node_name,
        n.database || '.' || n.schema || '.' || n.node_name as table_reference,
        f.key as column_name,
        {{ dbt_utils.generate_surrogate_key(['table_reference', 'column_name']) }} as dbt_unique_column_id,
        nullif(replace(replace(trim(f.value:description::string), '""', ''), 'TBD', ''), '') as description,
        coalesce(description is not null, false) as is_column_described
    from
        {{ ref('stg_dbt_manifest_deel__nodes') }} as n,
        lateral flatten(input => n.columns) as f
    where f.key is not null
),

snowflake_columns as ( -- some columns are not defined within the dbt project, these we get from snowflake data
    select
        table_reference,
        column_name,
        {{ dbt_utils.generate_surrogate_key(['table_reference', 'column_name']) }} as snowflake_unique_column_id,
        nullif(replace(replace(trim(comment), '""', ''), 'TBD', ''), '') as description,
        coalesce(description is not null, false) as is_column_described
    from {{ ref('stg_snowflake_public__columns') }}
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

dbt_columns_final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['dmc.node_id', 'dmc.column_name']) }} as unique_key,
        dmc.node_id,

        -- Strings
        dmc.dbt_unique_column_id,
        dmc.table_reference,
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
),

final as (
    select
        -- IDs
        unique_key,
        node_id,

        -- Strings
        table_reference,
        node_name,
        column_name,
        description,

        -- Numbers

        -- Booleans
        has_unique_test,
        has_not_null_test,
        is_primary_key_tested,
        is_column_defined,
        is_column_described,
        exists(select 1 from snowflake_columns where snowflake_unique_column_id = dbt_unique_column_id) as is_column_active,

        -- Timestamps

        -- Semi-structured data
        column_tests,
        column_test_type

    from dbt_columns_final

    union all

    select
        {{ dbt_utils.generate_surrogate_key(['table_reference', 'column_name']) }} as unique_key,
        null as node_id,
        table_reference,
        null as node_name,
        column_name,
        description,

        false as has_unique_test,
        false as has_not_null_test,
        false as is_primary_key_tested,
        false as is_column_defined,
        is_column_described,
        true as is_column_active,

        -- Timestamps

        -- Semi-structured data
        null as column_tests,
        null as column_test_type

    from snowflake_columns
    where
        not exists (select 1 from dbt_model_columns where dbt_unique_column_id = snowflake_unique_column_id)
        and exists (select 1 from dbt_model_columns where dbt_model_columns.table_reference = snowflake_columns.table_reference)
)

select *
from final
