-- stg_looker_deel__model_explores.sql

{{ config(
    materialized = 'view',
    schema = 'looker_deel',
    tags = ['hourly']
) }}

with final as (
    select

        -- Primary Key
        {{ dbt_utils.generate_surrogate_key(['lookml_model_name', 'name']) }} as unique_key,
        -- IDs


        -- strings
        lookml_model_name as model_name,
        group_label as model_label,
        name as explore_name,
        label as explore_label,
        description as explore_description,



        -- Numerics

        -- Booleans
        hidden as is_explore_hidden,

        -- timestamps
        _fivetran_synced

        -- Semi-structured Data



    from {{ source('looker', 'lookml_model_explore') }}
    where _fivetran_deleted = false
)

select *
from final
