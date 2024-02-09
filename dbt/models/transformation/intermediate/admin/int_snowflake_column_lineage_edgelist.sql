-- int_snowflake_column_lineage_edgelist.sql

{{ config(
    materialized = 'table',
    schema = 'admin',
    tags = ['daily']
) }}

-- Get most recent queries associated with running dbt models.
-- Exclude views. These have null "objects_modified" fields in access_history, and presumably can't be used for lineage.
with queries as (

    select distinct snowflake_query_id as query_id
    from {{ ref('int_dbt_model_executions') }}
    where
        materialization not in ('test', 'view')
        and snowflake_query_id is not null
        and query_started_at is not null
    qualify row_number() over (partition by model order by query_started_at desc) = 1

),

-- Get access history for each of the above queries
access_history as (

    select h.*
    from {{ ref('stg_snowflake_security_monitoring__access_history_archive') }} as h
        inner join queries as q
            on h.query_id = q.query_id

),

-- Recommended query from Snowflake docs for column lineage
access_history_flattened as (

    select
        basesources.value:"objectId"::string as source_object_id,
        basesources.value:"objectName"::string as source_object_name,
        basesources.value:"columnName"::string as source_column_name,
        'BASE' as source_column_type,
        om.value:"objectName"::string as target_object_name,
        columns_modified.value:"columnName"::string as target_column_name
    from
        access_history,
        lateral flatten(input => objects_modified) as om,
        lateral flatten(input => om.value:"columns", outer => true) as columns_modified,
        lateral flatten(
            input => columns_modified.value:"baseSources",
            outer => true
        ) as basesources

),

-- Create an edgelist showing source and target columns
edgelist as (

    select distinct
        source_object_name as source_table,
        source_column_name as source_column,
        target_object_name as target_table,
        target_column_name as target_column
    from access_history_flattened

),

-- Clean edgelist so that each columns follows {model_name}.{column_name}.
-- If table is raw, follow raw.{table_name}.{column_name}
-- Include is_sensitive boolean
final as (

    select
        case
            when e.source_table like 'RAW.%'
                then lower('raw.' || split(e.source_table, '.')[2] || '.' || e.source_column)
            else lower(split(e.source_table, '.')[2] || '.' || e.source_column)
        end as source,
        lower(split(e.target_table, '.')[2] || '.' || e.target_column) as target,
        e.source_table as source_table_reference,
        e.source_column,
        e.target_table as target_table_reference,
        e.target_column,
        boolor_agg(coalesce(dmd.is_sensitive, false)) as is_sensitive
    from edgelist as e
        left join {{ ref('int_database_model_details') }} as dmd
            on
                e.source_table = 'RAW.' || dmd.table_schema_snowflake || '.' || dmd.table_name_snowflake
                and e.source_column = dmd.column_name
    group by all

)

select *
from final
