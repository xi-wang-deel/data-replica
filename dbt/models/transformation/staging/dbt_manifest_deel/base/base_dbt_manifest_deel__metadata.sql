-- base_dbt_manifest_deel__metadata.sql

{{ config(
    materialized = 'view',
    schema = 'dbt_manifest_deel',
    tags = ['dbt_manifest']
) }}

with metadata as (
    select *
    from {{ source('dbt_manifest', 'metadata') }}
),

max_run_timestamp as (
    select max(run_timestamp) as latest_timestamp
    from metadata
),

-- this CTE brings in metadata object filtered for the latest invocation
-- this is done to then filter all manifest sources to only show the latest invocation
final as (
    select
        m.*,
        mrt.*
    from
        metadata as m
        inner join max_run_timestamp as mrt
            on m.run_timestamp = mrt.latest_timestamp
)

select * from final
