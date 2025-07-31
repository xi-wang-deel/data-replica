-- fact_custom_widgets.sql

{{
    config(
        materialized = 'table',
        database = env_var('SNOWFLAKE_ANALYTICS_DB'),
        schema = 'onboarding',
        tags = ['hourly', 'product']
    )
}}

with source_profile_widgets as (
    -- Select and filter the raw usage data for custom widgets only
    select
        profile_widget_id,
        custom_widget_id,
        profile_id,
        widget_id,
        position,
        widget_order,
        mobile_order,
        is_installed,
        deleted_at,
        created_at,
        updated_at
    from
        {{ ref('stg_deel_public__profile_widgets') }}
    where
        custom_widget_id is not null -- This is the key filter for custom widget events
),

profiles as (
    select
        profile_id,
        user_id,
        last_organization_id as organization_id
    from
        {{ ref('int_profile') }}
),

orgs as (
    select
        worker_profile_id,
        organization_id
    from
        {{ ref('int_contracts') }}
),


final as (
    select
        -- Primary Key for the fact table
        spw.profile_widget_id as unique_key,

        -- Foreign Keys to dimensions
        spw.custom_widget_id,
        spw.profile_id,
        dhp.user_id,
        cw.organization_id,

        -- Degenerate Dimensions from the source event
        spw.position,
        spw.widget_order,
        spw.mobile_order,
        spw.is_installed,

        -- Timestamps of the event
        spw.created_at,
        spw.updated_at,
        spw.deleted_at

    from
        source_profile_widgets as spw
        left join
            profiles as dhp
            on spw.profile_id = dhp.profile_id
        left join {{ ref('int_custom_widgets') }} as cw
            on spw.custom_widget_id = cw.custom_widget_id
)

select *
from
    final
