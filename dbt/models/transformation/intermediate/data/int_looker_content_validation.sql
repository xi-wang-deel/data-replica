-- int_looker_content_validation.sql

{{ config(
    materialized = 'table',
    schema = 'data_team',
    tags = ['hourly']
) }}

with unnested_errors as ( --Unnests Errors from Json
    select
        t.inserted_at as content_validatation_inserted_at,
        c.value:id::string as error_id,
        c.value:look:folder:id::string as look_folder_id,
        c.value:look:folder:name::string as look_folder_name,
        c.value:look:id::string as look_id,
        c.value:look:short_url::string as look_short_url,
        c.value:look:title::string as look_title,
        c.value:lookml_dashboard as lookml_dashboard,
        c.value:lookml_dashboard_element as lookml_dashboard_element,
        c.value:scheduled_plan as scheduled_plan,
        error.value as error
    from
        {{ ref('stg_looker_deel__content_validation') }} as t,
        lateral flatten(input => t.content_with_errors) as c,
        lateral flatten(input => c.value:errors) as error
),

final as (
    select

        -- Primary Key
        {{ dbt_utils.generate_surrogate_key(['error_id', 'error:explore_name::string', 'error:field_name::string']) }} as pk,

        -- IDs
        error_id,
        look_folder_id,
        look_folder_name,
        look_id,

        -- strings
        look_short_url,
        look_title,
        lookml_dashboard,
        lookml_dashboard_element,
        scheduled_plan,
        error:explore_name::string as explore_name,
        error:field_name::string as field_name,
        error:message::string as message,
        error:model_name::string as model_name,

        --Numerics

        --Booleans
        error:removable::boolean as is_removable,

        -- dates

        -- timestamps
        content_validatation_inserted_at

        -- Semi-structured Data

    from
        unnested_errors
)

select *
from final
