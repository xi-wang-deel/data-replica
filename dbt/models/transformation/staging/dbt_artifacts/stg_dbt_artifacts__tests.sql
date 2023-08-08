-- stg_dbt_artifacts__tests.sql

{{ config(
    materialized = 'view',
    schema = 'dbt_artifacts',
    tags = ['daily']
) }}

with final as (
    select
        command_invocation_id as invocation_id,
        null as schema,
        name as model,
        node_id,
        null as database,
        split_part(test_path, '/', 3) as folder,
        'test' as materialization,
        tags,
        depends_on_nodes
    from {{ source('dbt_artifacts', 'tests') }}
)

select *
from final
