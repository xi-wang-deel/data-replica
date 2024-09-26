-- fact_looker_model_explores.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'data_internal',
    tags = ['daily']
) }}

with explore_documentation as (
    select *
    from {{ ref('stg_google_sheets_deel__looker_explores_documentation') }}
),

slack_users as (
    select *
    from {{ ref('stg_slack_deel__users') }}
),

slack_user_groups as (
    select *
    from {{ ref('stg_slack_deel__user_groups') }}
),

slack_channels as (
    select *
    from {{ ref('stg_slack_deel__channel') }}
),

documentation_with_slack_datapoints as (
    select
        ed.*,
        su.slack_user_id as data_owner_slack_id,
        su2.slack_user_id as business_owner_slack_id,
        sug.user_group_id as team_owner_slack_group_id,
        sc.slack_channel_id as slack_channel_id

    from
        explore_documentation as ed
        left join slack_users as su
            on ed.data_owner_email = su.profile_email
        left join slack_users as su2
            on ed.business_owner_email = su2.profile_email
        left join slack_user_groups as sug
            on replace(ed.team_owner, '@', '') = sug.user_group_handle
        left join slack_channels as sc
            on replace(ed.slack_channel, '#', '') = sc.channel_name
),

final as (

    select

        -- Primary Key
        {{ dbt_utils.generate_surrogate_key(['me.model_name', 'me.explore_name']) }} as pk,

        -- IDs


        -- Strings
        me.model_name,
        me.explore_name,
        me.explore_label,
        coalesce(eo.description, me.explore_description) as explore_description,
        eo.team_owner,
        eo.data_owner_email,
        eo.explore_wiki,
        eo.business_owner_email,
        eo.slack_channel,
        eo.data_owner_slack_id,
        eo.business_owner_slack_id,
        eo.team_owner_slack_group_id,
        eo.slack_channel_id,

        --Numerics

        --Booleans
        me.is_explore_hidden,
        booland_agg(me.is_field_unused_last_90_days) as is_explore_unused_last_90_days

        -- Dates

        -- Timestamps

        -- Semi-structured Data

    from
        {{ ref('int_looker_model_explores_views_fields') }} as me
        left join documentation_with_slack_datapoints as eo
            on
                lower(me.model_name) = eo.explore_model
                and me.explore_name = eo.explore_name
                and me.explore_label = eo.explore_label
    {{ dbt_utils.group_by(n=15) }}
)

select *
from final
