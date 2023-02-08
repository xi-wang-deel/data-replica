{{
    config(
        materialized = 'view',
        schema = 'internal_metrics',
        tags = ['daily']
    )
}}

select *
from {{ source('dbt_artifacts', 'snapshot_executions') }}
