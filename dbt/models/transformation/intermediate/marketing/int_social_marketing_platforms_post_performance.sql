-- int_social_marketing_platforms_post_performance

{{ config(
    materialized = 'table',
    schema = 'marketing',
    tags = ['daily']
) }}

{% set platforms = dbt_utils.get_column_values(table=ref('stg_sproutsocial_deel__post_analytics'), column='platform_source') %}
{% set post_metric_columns = dbt_utils.get_filtered_columns_in_relation(
    from=ref('stg_sproutsocial_deel__post_analytics'),
    except=["post_id", "profile_id", "platform_source", "traffic_date"]
) %}

with tags as (
    select * from {{ ref('stg_sproutsocial_deel__tags') }}
),

-- get post analytics and explode the post tags array
post_analytics as (
    select * from {{ ref('stg_sproutsocial_deel__post_analytics') }} as pa
),

-- convert post analytics to long format; take for each platform its metrics
post_analytics_formatted as (
    {% for platform in platforms %}

    {% set platform_post_metric_columns = [] %}
    {% for post_metric_column in post_metric_columns %}
        {% if post_metric_column.lower().startswith(platform) %}
        {% do platform_post_metric_columns.append(post_metric_column ~ ' as ' ~ (post_metric_column | lower | replace(platform ~ '_', ''))) %}
        {% endif %}
    {% endfor %}
    
    select
    profile_id,
    platform_source,
    traffic_date,
    post_id,
    post_category,
    post_type,
    post_content_category,
    post_hashtags,
    post_tags_internal,
    {%- if platform_post_metric_columns %}
        {{ platform_post_metric_columns | join(',\n') }}
    {% endif -%}
    from post_analytics
        where platform_source = '{{ platform }}'

        {% if not loop.last %}union all by name{% endif %}
    {% endfor %}
),

post_analytics_with_tags as (
    select
        paf.*,
        tag.value::varchar as post_tag_id,
        -- count the number of post tags for each post used as denominator for the post metrics
        iff(post_tag_id is null, 1, count(post_tag_id) over (partition by post_id)) as num_post_tags
    from post_analytics_formatted as paf
    left join lateral flatten(input => split(post_tags_internal, ',') , outer => true) as tag
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['post.profile_id', 'post.platform_source', 'post.traffic_date', 'post.post_id', 'post.post_tag_id']) }} as unique_key,
        post.profile_id,
        post.platform_source,
        post.traffic_date,
        post.post_id,
        post.post_category,
        post.post_type,
        post.post_content_category,
        post.post_hashtags,
        post.post_tag_id,
        tag.tag_type as post_tag_type,
        tag.tag as post_tag,
        -- Post Metrics: duplicated by the number of post tags, divide by it to make sure the metrics totals are correct
        coalesce(post.post_comments / post.num_post_tags, 0) as post_comments,
        coalesce(post.post_reactions / post.num_post_tags, 0) as post_reactions,
        coalesce(post.post_shares / post.num_post_tags, 0) as post_shares,
        coalesce(post.post_clicks / post.num_post_tags, 0) as post_clicks,
        coalesce(post.post_video_views / post.num_post_tags, 0) as post_video_views,
        coalesce(post.post_paid_video_views / post.num_post_tags, 0) as post_paid_video_views,
        coalesce(post.post_organic_video_views / post.num_post_tags, 0) as post_organic_video_views,
        coalesce(post.post_impressions / post.num_post_tags, 0) as post_impressions,
        coalesce(post.post_paid_impressions / post.num_post_tags, 0) as post_paid_impressions,
        coalesce(post.post_organic_impressions / post.num_post_tags, 0) as post_organic_impressions,
        coalesce(post.post_engagements / post.num_post_tags, 0) as post_engagements,
        coalesce(post.post_saves / post.num_post_tags, 0) as post_saves,
        coalesce(post.post_story_replies / post.num_post_tags, 0) as post_story_replies,
        coalesce(post.post_other_engagements / post.num_post_tags, 0) as post_other_engagements,
        coalesce(post.post_other_clicks / post.num_post_tags, 0) as post_other_clicks,
        coalesce(post.post_subscribers_gained / post.num_post_tags, 0) as post_subscribers_gained,
        coalesce(post.post_likes / post.num_post_tags, 0) as post_likes,
        coalesce(post.post_dislikes / post.num_post_tags, 0) as post_dislikes,
        -- Tag level metrics, inflated by the number of tags per post
        coalesce(post.post_comments, 0) as post_tag_comments,
        coalesce(post.post_reactions, 0) as post_tag_reactions,
        coalesce(post.post_shares, 0) as post_tag_shares,
        coalesce(post.post_clicks, 0) as post_tag_clicks,
        coalesce(post.post_video_views, 0) as post_tag_video_views,
        coalesce(post.post_paid_video_views, 0) as post_tag_paid_video_views,
        coalesce(post.post_organic_video_views, 0) as post_tag_organic_video_views,
        coalesce(post.post_impressions, 0) as post_tag_impressions,
        coalesce(post.post_paid_impressions, 0) as post_tag_paid_impressions,
        coalesce(post.post_organic_impressions, 0) as post_tag_organic_impressions,
        coalesce(post.post_engagements, 0) as post_tag_engagements,
        coalesce(post.post_saves, 0) as post_tag_saves,
        coalesce(post.post_story_replies, 0) as post_tag_story_replies,
        coalesce(post.post_other_engagements, 0) as post_tag_other_engagements,
        coalesce(post.post_other_clicks, 0) as post_tag_other_clicks,
        coalesce(post.post_subscribers_gained, 0) as post_tag_subscribers_gained,
        coalesce(post.post_likes, 0) as post_tag_likes,
        coalesce(post.post_dislikes, 0) as post_tag_dislikes
    from post_analytics_with_tags as post
    left join tags as tag
        on post.post_tag_id = tag.tag_id
    
)

select * from final
