-- dim_dbt_models.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'admin',
    tags = ['daily'],
) }}

with all_tables as (
    select
        lower(database) as database,
        lower(schema) as schema,
        case -- account for naming with a '.' for sources
            when model_type is null then split_part(resource_name, '.', 2)
            else resource_name
        end as model,
        lower(database) || '.' || lower(schema) || '.' || model as table_reference,
        model_type,
        coalesce(materialized, 'no_materialization') as materialization_type,
        macro_dependencies,
        hard_coded_references,
        is_described,
        is_enabled
    from {{ ref('int_all_graph_resources') }}
    where
        materialization_type not in ('test', 'seed')
        and database not in ('snowflake') -- remove to avoid dupes, also removes nulls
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

fct_hard_coded_references as (
    select
        model,
        count(*) as num_hardcoded_references
    from {{ ref('fct_hard_coded_references') }}
    group by 1
),

fct_staging_dependent_on_staging as (
    select
        parent as model,
        count(distinct child) as num_stg_depend_stg
    from {{ ref('fct_staging_dependent_on_staging') }}
    group by 1
),

fct_staging_dependent_on_marts_or_intermediate as (
    select
        parent as model,
        count(distinct child) as num_stg_depend_int_mart
    from {{ ref('fct_staging_dependent_on_marts_or_intermediate') }}
    group by 1
),

fct_unused_sources as (
    select parent as model
    from {{ ref('fct_unused_sources') }}
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['at.database', 'at.schema', 'at.model', 'at.model_type']) }} as unique_key,
        at.table_reference,
        at.database,
        at.schema,
        at.model,
        at.model_type,
        at.materialization_type,
        at.macro_dependencies,
        at.hard_coded_references,
        hcr.num_hardcoded_references,
        scd.num_columns_defined,
        scd.num_columns_described,
        sds.num_stg_depend_stg,
        dmi.num_stg_depend_int_mart,
        ts.num_tests,
        ts.is_primary_key_tested,
        at.is_described,
        at.is_enabled,
        us.model is not null as is_source_unused
    from
        all_tables as at
        left join fct_hard_coded_references as hcr
            on at.model = hcr.model
        left join fct_staging_dependent_on_staging as sds
            on at.model = sds.model
        left join fct_staging_dependent_on_marts_or_intermediate as dmi
            on at.model = dmi.model
        left join fct_unused_sources as us
            on at.schema || '.' || at.model = us.model
        left join int_model_test_summary as ts
            on at.model = ts.model
        left join stg_snowflake_public__columns as scd
            on at.table_reference = scd.table_reference
)

select *
from final
