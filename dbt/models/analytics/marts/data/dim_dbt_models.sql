-- dim_dbt_models.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'admin',
    tags = ['dbt_project_evaluator']
) }}

with all_tables as (
    select
        split_part(split_part(directory_path, '/', 3), '/', 1) as parent_directory_cleaned, -- use split to grab the
        split_part(split_part(directory_path, '/', 4), '/', 1) as sub_directory_cleaned, -- use split to grab the
        iff((
            directory_path like 'models/analytics/marts%'
            or directory_path like 'models/transformation/intermediate%'
            or directory_path like 'models/transformation/staging%'
        ), parent_directory_cleaned, null) as parent_directory,
        iff(parent_directory is not null, sub_directory_cleaned, null) as sub_directory,
        lower(database) as database,
        lower(schema) as schema,
        case -- account for naming with a '.' for sources
            when model_type is null then split_part(resource_name, '.', 2)
            else resource_name
        end as model,
        lower(database) || '.' || lower(schema) || '.' || model as table_reference,
        model_type,
        materialized as materialization_type,
        is_described,
        is_enabled
    from {{ ref('int_all_graph_resources') }}
    where
        materialization_type not in ('test', 'seed')
        and materialized is not null -- remove sources/raw
        and database not in ('snowflake') -- remove to avoid dupes, also removes nulls
        and parent_directory is not null
),

stg_snowflake_public__columns as (
    select
        table_reference,
        table_catalog,
        table_schema,
        table_name,
        count(*) as num_columns_defined,
        sum(iff(is_column_described = true, 1, 0)) as num_columns_described
    from {{ ref('stg_snowflake_public__columns') }}
    group by 1, 2, 3, 4
),

int_model_test_summary as (
    select
        resource_name as model,
        is_primary_key_tested,
        number_of_tests_on_model as num_tests
    from {{ ref('int_model_test_summary') }}
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['at.database', 'at.schema', 'at.model', 'at.model_type']) }} as unique_key,
        at.table_reference,
        at.parent_directory,
        at.sub_directory,
        at.database,
        at.schema,
        at.model,
        at.model_type,
        at.materialization_type,
        coalesce(scd.num_columns_defined, 0) as num_columns_defined,
        coalesce(scd.num_columns_described, 0) as num_columns_described,
        num_columns_defined - num_columns_described as num_columns_undescribed,
        coalesce(ts.is_primary_key_tested, false) as is_primary_key_tested,
        at.is_described,
        at.is_enabled
    from
        all_tables as at
        left join int_model_test_summary as ts
            on at.model = ts.model
        left join stg_snowflake_public__columns as scd
            on at.table_reference = scd.table_reference
)

select *
from final
