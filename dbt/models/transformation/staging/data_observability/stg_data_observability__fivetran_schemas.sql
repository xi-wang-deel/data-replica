-- stg_data_observability__fivetran_schemas

{{ config(
    materialized = 'view',
    schema = 'data_team',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['id', 'connector_id']) }} as unique_key,

        id as fivetran_schema_id,
        connector_id,

        -- Strings
        name_in_source,
        name_in_destination

    from {{ source('data_observability', 'fivetran_schemas') }}
)

select *
from final
