-- int_looker_content_validation

{{ config(
    materialized = 'table',
    schema = 'data_internal',
    tags = ['hourly']
) }}

with unnested_errors as ( --Unnests Errors from Json
    select
        t.inserted_at as content_validatation_inserted_at,
        c.value:id::string as error_id,
        c.value:scheduled_plan as scheduled_plan,
        c.value:look:folder:id::string as look_folder_id,
        c.value:look:folder:name::string as look_folder_name,
        c.value:look:id::string as look_id,
        c.value:look:short_url::string as look_short_url,
        c.value:look:title::string as look_title,
        c.value:dashboard:id::string as dashboard_id,
        c.value:dashboard:url::string as dashboard_url,
        c.value:dashboard:folder:id::string as dashboard_folder_id,
        c.value:dashboard:folder:name::string as dashboard_folder_name,
        c.value:dashboard:title::string as dashboard_title,
        c.value:dashboard_element:title::string as dashboard_element_title,
        error.value as error,
        error.index as error_index
    from
        {{ ref('stg_looker_deel__content_validation') }} as t,
        lateral flatten(input => t.content_with_errors) as c,
        lateral flatten(input => c.value:errors) as error
),

final as (
    select

        -- Primary Key
        {{ dbt_utils.generate_surrogate_key(['error_id', 'error:explore_name::string', 'error:field_name::string', 'error_index']) }} as pk,

        -- IDs
        error_id,
        coalesce(look_folder_id, dashboard_folder_id) as folder_id,
        look_id,
        dashboard_id,

        -- strings
        coalesce(look_folder_name, dashboard_folder_name) as folder_name,
        iff(look_title is not null, 'look', 'dashboard') as element_category,
        concat('https:/deel.cloud.looker.com', coalesce(look_short_url, dashboard_url)) as element_path,
        coalesce(look_title, dashboard_element_title) as element_title,
        dashboard_title,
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
