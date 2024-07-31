-- stg_looker_deel__content_validation.sql

{{ config(
    materialized = 'view',
    schema = 'looker_deel',
    tags = ['hourly']
) }}

with final as (
    select

        -- Primary Key

        -- IDs
        {{ dbt_utils.generate_surrogate_key(['inserted_at']) }} as unique_key,


        -- strings



        -- Numerics
        computation_time,
        total_alerts_validated,
        total_dashboard_elements_validated,
        total_dashboard_filters_validated,
        total_explores_validated,
        total_looks_validated,
        total_scheduled_plans_validated,


        -- Booleans


        -- timestamps
        inserted_at,

        -- Semi-structured Data
        content_with_errors


    from {{ source('api', 'looker_content_validation') }}
)

select *
from final
