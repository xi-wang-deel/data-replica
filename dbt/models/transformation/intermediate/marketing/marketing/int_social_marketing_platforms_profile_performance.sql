-- int_social_marketing_platforms_profile_performance

{{ config(
    materialized = 'table',
    schema = 'marketing',
    tags = ['daily']
) }}

{% set platforms = dbt_utils.get_column_values(table=ref('stg_sproutsocial_deel__profile_analytics'), column='platform_source') %}
{% set profile_metric_columns = dbt_utils.get_filtered_columns_in_relation(
    from=ref('stg_sproutsocial_deel__profile_analytics'),
    except=["profile_id", "platform_source", "traffic_date"]
) %}

with profile_analytics as (
    select * from {{ ref('stg_sproutsocial_deel__profile_analytics') }}
),

-- convert profile analytics to long format; take for each platform its metrics
profile_analytics_formatted as (
    {% for platform in platforms %}

    {% set platform_profile_metric_columns = [] %}
    {% for profile_metric_column in profile_metric_columns %}
        {% if profile_metric_column.lower().startswith(platform) %}
        {% do platform_profile_metric_columns.append(profile_metric_column ~ ' as ' ~ (profile_metric_column | lower | replace(platform ~ '_', ''))) %}
        {% endif %}
    {% endfor %}

    select
    unique_key,
    profile_id,
    platform_source,
    traffic_date,
    {%- if platform_profile_metric_columns %}
        {{ platform_profile_metric_columns | join(',\n') }}
    {% endif -%}
    from profile_analytics
        where platform_source = '{{ platform }}'

        {% if not loop.last %}union all by name{% endif %}
    {% endfor %}
),

final as (
    select
        unique_key,
        profile_id,
        platform_source,
        traffic_date,
        -- Profile Metrics
        coalesce(profile_followers, 0) as profile_followers,
        coalesce(profile_net_follower_growth, 0) as profile_net_follower_growth,
        coalesce(profile_engagements, 0) as profile_engagements,
        coalesce(profile_impressions, 0) as profile_impressions,
        coalesce(profile_paid_impressions, 0) as profile_paid_impressions,
        coalesce(profile_organic_impressions, 0) as profile_organic_impressions,
        coalesce(profile_reactions, 0) as profile_reactions,
        coalesce(profile_comments, 0) as profile_comments,
        coalesce(profile_shares, 0) as profile_shares,
        coalesce(profile_story_replies, 0) as profile_story_replies,
        coalesce(profile_saves, 0) as profile_saves,
        coalesce(profile_likes, 0) as profile_likes,
        coalesce(profile_reposts, 0) as profile_reposts
    from profile_analytics_formatted
)

select * from final
