-- int_custom_widgets

{{
  config(
    materialized = 'table',
    schema = 'onboarding',
    tags = ['hourly', 'onboarding']
  )
}}

with custom_widgets as (
    select
        custom_widget_id,
        organization_id,
        title,
        description,
        is_enabled,
        is_global,
        workers_only,
        created_at,
        updated_at,
        deleted_at,
        created_by
    from {{ ref('stg_deel_public__custom_widgets') }}
),

widget_to_entity_agg as (
    -- Aggregate all legal entities linked to a single custom widget
    select
        custom_widget_id,
        organization_id,
        array_agg(entity_id) as custom_widget_legal_entities
    from {{ ref('stg_deel_public__custom_widget_entities') }}
    group by all
),

widget_links_agg as (
    -- Aggregate all links associated with a single custom widget
    select
        custom_widget_id,
        array_agg(object_construct('title', title, 'url', url, 'description', description)) as custom_widget_links
    from {{ ref('stg_deel_public__custom_widget_links') }}
    group by all
),

final as (
    select
        cw.custom_widget_id,
        cw.organization_id,
        cw.title as widget_name,
        cw.description,
        cw.is_enabled,
        cw.is_global,
        cw.workers_only,
        wea.custom_widget_legal_entities is not null as is_entity_specific,
        wea.custom_widget_legal_entities,
        wla.custom_widget_links is not null as has_links,
        wla.custom_widget_links,
        cw.created_at,
        cw.updated_at,
        cw.deleted_at,
        cw.created_by as created_by_user_id

    from custom_widgets as cw
        left join widget_to_entity_agg as wea
            on
                cw.custom_widget_id = wea.custom_widget_id
                and cw.organization_id = wea.organization_id
        left join widget_links_agg as wla
            on cw.custom_widget_id = wla.custom_widget_id
)

select *
from final
