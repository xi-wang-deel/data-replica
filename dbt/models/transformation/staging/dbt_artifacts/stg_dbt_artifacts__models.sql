-- stg_dbt_artifacts__models.sql

{{ config(
    materialized = 'view',
    schema = 'dbt_artifacts',
    tags = ['daily']
) }}

with final as (
    select
        command_invocation_id as invocation_id,
        schema,
        name as model,
        node_id,
        database,
        split_part(path, '/', 3) as folder,
        materialization,
        tags,
        depends_on_nodes
    from {{ source('dbt_artifacts', 'models') }}
)

select *
from final
