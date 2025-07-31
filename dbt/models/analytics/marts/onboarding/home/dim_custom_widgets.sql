-- dim_custom_widgets.sql

{{
    config(
        materialized = 'view',
        database = env_var('SNOWFLAKE_ANALYTICS_DB'),
        schema = 'onboarding',
        tags = ['hourly', 'product']
    )
}}

with final as (

    select
        custom_widget_id,
        organization_id,
        widget_name,
        description,
        is_enabled,
        is_global,
        workers_only,
        is_entity_specific,
        custom_widget_legal_entities,
        has_links,
        custom_widget_links,
        created_at,
        updated_at,
        deleted_at,
        created_by_user_id
    from
        {{ ref('int_custom_widgets') }}

)

select *
from
    final
