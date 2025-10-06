-- social_marketing_platforms_performance.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'marketing',
    tags = ['daily']
) }}

with profile_performance as (
    select * from {{ ref('int_social_marketing_platforms_profile_performance') }}
),

post_performance as (
    select * from {{ ref('int_social_marketing_platforms_post_performance') }}
),

final as (
    select
        coalesce(profile_performance.unique_key, post_performance.unique_key) as unique_key,
        coalesce(profile_performance.profile_id, post_performance.profile_id) as profile_id,
        coalesce(profile_performance.platform_source, post_performance.platform_source) as platform_source,
        coalesce(profile_performance.traffic_date, post_performance.traffic_date) as traffic_date,
        post_performance.post_id,
        post_performance.post_category,
        post_performance.post_type,
        post_performance.post_content_category,
        post_performance.post_hashtags,
        post_performance.post_tag_id,
        post_performance.post_tag_type,
        post_performance.post_tag,
        -- Profile Metrics
        coalesce(profile_performance.profile_followers, 0) as profile_followers,
        coalesce(profile_performance.profile_net_follower_growth, 0) as profile_net_follower_growth,
        coalesce(profile_performance.profile_engagements, 0) as profile_engagements,
        coalesce(profile_performance.profile_impressions, 0) as profile_impressions,
        coalesce(profile_performance.profile_paid_impressions, 0) as profile_paid_impressions,
        coalesce(profile_performance.profile_organic_impressions, 0) as profile_organic_impressions,
        coalesce(profile_performance.profile_reactions, 0) as profile_reactions,
        coalesce(profile_performance.profile_comments, 0) as profile_comments,
        coalesce(profile_performance.profile_shares, 0) as profile_shares,
        coalesce(profile_performance.profile_story_replies, 0) as profile_story_replies,
        coalesce(profile_performance.profile_saves, 0) as profile_saves,
        coalesce(profile_performance.profile_likes, 0) as profile_likes,
        coalesce(profile_performance.profile_reposts, 0) as profile_reposts,
        -- Post Metrics
        coalesce(post_performance.post_comments, 0) as post_comments,
        coalesce(post_performance.post_reactions, 0) as post_reactions,
        coalesce(post_performance.post_shares, 0) as post_shares,
        coalesce(post_performance.post_clicks, 0) as post_clicks,
        coalesce(post_performance.post_video_views, 0) as post_video_views,
        coalesce(post_performance.post_paid_video_views, 0) as post_paid_video_views,
        coalesce(post_performance.post_organic_video_views, 0) as post_organic_video_views,
        coalesce(post_performance.post_impressions, 0) as post_impressions,
        coalesce(post_performance.post_paid_impressions, 0) as post_paid_impressions,
        coalesce(post_performance.post_organic_impressions, 0) as post_organic_impressions,
        coalesce(post_performance.post_engagements, 0) as post_engagements,
        coalesce(post_performance.post_saves, 0) as post_saves,
        coalesce(post_performance.post_story_replies, 0) as post_story_replies,
        coalesce(post_performance.post_other_engagements, 0) as post_other_engagements,
        coalesce(post_performance.post_other_clicks, 0) as post_other_clicks,
        coalesce(post_performance.post_subscribers_gained, 0) as post_subscribers_gained,
        coalesce(post_performance.post_likes, 0) as post_likes,
        coalesce(post_performance.post_dislikes, 0) as post_dislikes,
        coalesce(post_performance.post_tag_comments, 0) as post_tag_comments,
        coalesce(post_performance.post_tag_reactions, 0) as post_tag_reactions,
        coalesce(post_performance.post_tag_shares, 0) as post_tag_shares,
        coalesce(post_performance.post_tag_clicks, 0) as post_tag_clicks,
        coalesce(post_performance.post_tag_video_views, 0) as post_tag_video_views,
        coalesce(post_performance.post_tag_paid_video_views, 0) as post_tag_paid_video_views,
        coalesce(post_performance.post_tag_organic_video_views, 0) as post_tag_organic_video_views,
        coalesce(post_performance.post_tag_impressions, 0) as post_tag_impressions,
        coalesce(post_performance.post_tag_paid_impressions, 0) as post_tag_paid_impressions,
        coalesce(post_performance.post_tag_organic_impressions, 0) as post_tag_organic_impressions,
        coalesce(post_performance.post_tag_engagements, 0) as post_tag_engagements,
        coalesce(post_performance.post_tag_saves, 0) as post_tag_saves,
        coalesce(post_performance.post_tag_story_replies, 0) as post_tag_story_replies,
        coalesce(post_performance.post_tag_other_engagements, 0) as post_tag_other_engagements,
        coalesce(post_performance.post_tag_other_clicks, 0) as post_tag_other_clicks,
        coalesce(post_performance.post_tag_subscribers_gained, 0) as post_tag_subscribers_gained,
        coalesce(post_performance.post_tag_likes, 0) as post_tag_likes,
        coalesce(post_performance.post_tag_dislikes, 0) as post_tag_dislikes
    from profile_performance
    full outer join post_performance
        on profile_performance.unique_key = post_performance.unique_key
)

select * from final
