{{ config(
    schema = "marketing",
    materialized = "table"
) }}

select * from {{ source('dbt_heap_transformation', 'base_sessions') }}
