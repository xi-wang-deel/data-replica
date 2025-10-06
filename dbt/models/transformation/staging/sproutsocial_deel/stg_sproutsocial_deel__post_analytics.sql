-- stg_sproutsocial_deel__post_analytics.sql

{{ config(
    materialized = 'view',
    schema = 'sproutsocial_deel',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(
            ['profile_id__sprout_social', 'profile_network__sprout_social', 'date::date', 'post_guid___post__sprout_social']
        ) }} as unique_key,
        profile_id__sprout_social as profile_id,
        post_guid___post__sprout_social as post_id,

        -- Strings
        lower(iff(profile_network__sprout_social = 'LinkedIn (Company)', 'linkedin', profile_network__sprout_social)) as platform_source,
        lower(post_category___messages__post__sprout_social) as post_category,
        lower(post_type___messages__post__sprout_social) as post_type,
        lower(post_content_category___post__sprout_social) as post_content_category,
        lower(post_hashtags___post__sprout_social) as post_hashtags,
        lower(post_tags_internal___post__sprout_social) as post_tags_internal,
        -- Facebook
        coalesce(comments___post__facebook__sprout_social, 0) as facebook_post_comments,
        coalesce(reactions___post__facebook__sprout_social, 0) as facebook_post_reactions,
        coalesce(shares___post__facebook__sprout_social, 0) as facebook_post_shares,
        coalesce(link_clicks___post__facebook__sprout_social, 0) as facebook_post_clicks,
        coalesce(other_content_clicks___post__facebook__sprout_social, 0) as facebook_post_other_clicks,
        coalesce(organic_impressions___post__facebook__sprout_social, 0) as facebook_post_organic_impressions,
        coalesce(paid_impressions___post__facebook__sprout_social, 0) as facebook_post_paid_impressions,
        facebook_post_organic_impressions + facebook_post_paid_impressions as facebook_post_impressions,
        coalesce(organic_video_views___post__facebook__sprout_social, 0) as facebook_post_organic_video_views,
        coalesce(paid_video_views___post__facebook__sprout_social, 0) as facebook_post_paid_video_views,
        facebook_post_organic_video_views + facebook_post_paid_video_views as facebook_post_video_views,
        -- Facebook Engagements = Reactions + Comments + Shares + Post Link Clicks + Other Post Clicks
        facebook_post_reactions
        + facebook_post_comments
        + facebook_post_shares
        + facebook_post_clicks
        + facebook_post_other_clicks as facebook_post_engagements,
        -- Instagram
        coalesce(impressions___post__instagram__sprout_social, 0) as instagram_post_impressions,
        coalesce(comments___post__instagram__sprout_social, 0) as instagram_post_comments,
        coalesce(likes___post__instagram__sprout_social, 0) as instagram_post_likes,
        coalesce(saves___post__instagram__sprout_social, 0) as instagram_post_saves,
        coalesce(shares___post__instagram__sprout_social, 0) as instagram_post_shares,
        coalesce(story_replies___post__instagram__sprout_social, 0) as instagram_post_story_replies,
        coalesce(video_views___post__instagram__sprout_social, 0) as instagram_post_video_views,
        -- Instagram Engagements = Likes + Comments + Shares + Saves + Story Replies
        instagram_post_likes
        + instagram_post_comments
        + instagram_post_shares
        + instagram_post_saves
        + instagram_post_story_replies as instagram_post_engagements,
        -- Linkedin
        coalesce(impressions___post__linkedin__sprout_social, 0) as linkedin_post_impressions,
        coalesce(comments___post__linkedin__sprout_social, 0) as linkedin_post_comments,
        coalesce(post_clicks_all___post__linkedin__sprout_social, 0) as linkedin_post_clicks,
        coalesce(reactions___post__linkedin__sprout_social, 0) as linkedin_post_reactions,
        coalesce(shares___post__linkedin__sprout_social, 0) as linkedin_post_shares,
        coalesce(video_views___post__linkedin__sprout_social, 0) as linkedin_post_video_views,
        -- Linkedin Engagements = Reactions + Comments + Shares + Post Clicks (All)
        linkedin_post_reactions
        + linkedin_post_comments
        + linkedin_post_shares
        + linkedin_post_clicks as linkedin_post_engagements,
        -- Tiktok
        coalesce(impressions___post__tiktok__sprout_social, 0) as tiktok_post_impressions,
        coalesce(comments___post__tiktok__sprout_social, 0) as tiktok_post_comments,
        coalesce(likes___post__tiktok__sprout_social, 0) as tiktok_post_likes,
        coalesce(shares___post__tiktok__sprout_social, 0) as tiktok_post_shares,
        coalesce(video_views___post__tiktok__sprout_social, 0) as tiktok_post_video_views,
        -- Tiktok Engagements = Likes + Comments + Shares
        tiktok_post_likes
        + tiktok_post_comments
        + tiktok_post_shares as tiktok_post_engagements,
        -- Twitter
        coalesce(impressions___post__twitter__sprout_social, 0) as twitter_post_impressions,
        coalesce(likes___post__twitter__sprout_social, 0) as twitter_post_likes,
        coalesce(reposts___post__twitter__sprout_social, 0) as twitter_post_reposts,
        coalesce(post_link_clicks___post__twitter__sprout_social, 0) as twitter_post_clicks,
        coalesce(other_post_clicks___post__twitter__sprout_social, 0) as twitter_post_other_clicks,
        coalesce(other_engagements___post__twitter__sprout_social, 0) as twitter_post_other_engagements,
        coalesce(video_views___post__twitter__sprout_social, 0) as twitter_post_video_views,
        coalesce(comments___post__twitter__sprout_social, 0) as twitter_post_comments, -- @replies
        -- Twitter Engagements = Likes + @Replies + Reposts + Post Link Clicks + Other Post Clicks + Other Engagements
        twitter_post_likes
        + twitter_post_comments
        + twitter_post_reposts
        + twitter_post_clicks
        + twitter_post_other_clicks
        + twitter_post_other_engagements as twitter_post_engagements,
        -- Youtube
        coalesce(annotation_clicks___post__youtube__sprout_social, 0) + coalesce(card_clicks___post__youtube__sprout_social, 0) as youtube_post_clicks,
        coalesce(shares___post__youtube__sprout_social, 0) as youtube_post_shares,
        coalesce(subscribers_gained___post__youtube__sprout_social, 0) as youtube_post_subscribers_gained,
        coalesce(video_comments___post__youtube__sprout_social, 0) as youtube_post_comments,
        coalesce(video_dislikes___post__youtube__sprout_social, 0) as youtube_post_dislikes,
        coalesce(video_likes___post__youtube__sprout_social, 0) as youtube_post_likes,
        coalesce(video_views___post__youtube__sprout_social, 0) as youtube_post_video_views,
        -- Youtube Video Engagements = Comments + Likes + Dislikes + Shares + Subscribers Gained + Annotation Clicks + Card Clicks
        youtube_post_comments
        + youtube_post_likes
        + youtube_post_dislikes
        + youtube_post_shares
        + youtube_post_subscribers_gained
        + youtube_post_clicks as youtube_post_engagements,

        -- Dates
        date::date as traffic_date,
        post_created_time___post__sprout_social::timestamp as post_created_time
    from {{ source('sproutsocial', 'sproutsocial_post_analytics') }}
)

select * from final
