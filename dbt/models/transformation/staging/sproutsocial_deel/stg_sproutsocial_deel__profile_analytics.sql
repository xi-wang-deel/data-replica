-- stg_sproutsocial_deel__profile_analytics.sql

{{ config(
    materialized = 'view',
    schema = 'sproutsocial_deel',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(
            ['profile_id__sprout_social', 'profile_network__sprout_social', 'date::date']
        ) }} as unique_key,
        profile_id__sprout_social as profile_id,

        -- Strings
        lower(iff(profile_network__sprout_social = 'LinkedIn (Company)', 'linkedin', profile_network__sprout_social)) as platform_source,
        -- Facebook
        coalesce(fans___profile__facebook__sprout_social, 0) as facebook_profile_followers,
        coalesce(paid_impressions___profile__facebook__sprout_social, 0) as facebook_profile_paid_impressions,
        coalesce(organic_impressions___profile__facebook__sprout_social, 0) as facebook_profile_organic_impressions,
        facebook_profile_organic_impressions + facebook_profile_paid_impressions as facebook_profile_impressions,
        coalesce(reactions___profile__facebook__sprout_social, 0) as facebook_profile_reactions,
        coalesce(comments___profile__facebook__sprout_social, 0) as facebook_profile_comments,
        coalesce(shares___profile__facebook__sprout_social, 0) as facebook_profile_shares,
        coalesce(post_link_clicks___profile__facebook__sprout_social, 0) as facebook_profile_post_clicks,
        coalesce(other_post_clicks___profile__facebook__sprout_social, 0) as facebook_profile_other_post_clicks,
        coalesce(net_page_likes___profile__facebook__sprout_social, 0) as facebook_profile_net_follower_growth,
        -- Facebook Engagements = Reactions + Comments + Shares + Post Link Clicks + Other Post Clicks
        facebook_profile_reactions
        + facebook_profile_comments
        + facebook_profile_shares
        + facebook_profile_post_clicks
        + facebook_profile_other_post_clicks as facebook_profile_engagements,
        -- Instagram
        coalesce(followers___profile__instagram__sprout_social, 0) as instagram_profile_followers,
        coalesce(impressions___profile__instagram__sprout_social, 0) as instagram_profile_impressions,
        coalesce(shares___profile__instagram__sprout_social, 0) as instagram_profile_shares,
        coalesce(story_replies___profile__instagram__sprout_social, 0) as instagram_profile_story_replies,
        coalesce(saves___profile__instagram__sprout_social, 0) as instagram_profile_saves,
        coalesce(likes___profile__instagram__sprout_social, 0) as instagram_profile_likes,
        coalesce(comments___profile__instagram__sprout_social, 0) as instagram_profile_comments,
        coalesce(net_follower_growth___profile__instagram__sprout_social, 0) as instagram_profile_net_follower_growth,
        -- Instagram Engagements = Likes + Comments + Shares + Saves + Story Replies
        instagram_profile_likes
        + instagram_profile_comments
        + instagram_profile_shares
        + instagram_profile_saves
        + instagram_profile_story_replies as instagram_profile_engagements,
        -- Linkedin
        coalesce(followers___profile__linkedin__sprout_social, 0) as linkedin_profile_followers,
        coalesce(impressions___profile__linkedin__sprout_social, 0) as linkedin_profile_impressions,
        coalesce(comments___profile__linkedin__sprout_social, 0) as linkedin_profile_comments,
        coalesce(post_clicks_all___profile__linkedin__sprout_social, 0) as linkedin_profile_post_clicks,
        coalesce(reactions___profile__linkedin__sprout_social, 0) as linkedin_profile_reactions,
        coalesce(shares___profile__linkedin__sprout_social, 0) as linkedin_profile_shares,
        coalesce(net_follower_growth___profile__linkedin__sprout_social, 0) as linkedin_profile_net_follower_growth,
        -- Linkedin Engagements = Reactions + Comments + Shares + Post Clicks (All)
        linkedin_profile_reactions
        + linkedin_profile_comments
        + linkedin_profile_shares
        + linkedin_profile_post_clicks as linkedin_profile_engagements,
        -- Tiktok
        coalesce(followers_count___profile__tiktok__sprout_social, 0) as tiktok_profile_followers,
        coalesce(comments___profile__tiktok__sprout_social, 0) as tiktok_profile_comments,
        coalesce(likes___profile__tiktok__sprout_social, 0) as tiktok_profile_likes,
        coalesce(shares___profile__tiktok__sprout_social, 0) as tiktok_profile_shares,
        coalesce(video_views___profile__tiktok__sprout_social, 0) as tiktok_profile_impressions,
        coalesce(net_follower_growth___profile__tiktok__sprout_social, 0) as tiktok_profile_net_follower_growth,
        -- Tiktok Engagements = Likes + Comments + Shares
        tiktok_profile_likes
        + tiktok_profile_comments
        + tiktok_profile_shares as tiktok_profile_engagements,
        -- Twitter
        coalesce(followers___profile__twitter__sprout_social, 0) as twitter_profile_followers,
        coalesce(impressions___profile__twitter__sprout_social, 0) as twitter_profile_impressions,
        coalesce(likes___profile__twitter__sprout_social, 0) as twitter_profile_likes,
        coalesce(replies___profile__twitter__sprout_social, 0) as twitter_profile_comments,
        coalesce(reposts___profile__twitter__sprout_social, 0) as twitter_profile_reposts,
        coalesce(post_link_clicks___profile__twitter__sprout_social, 0) as twitter_profile_post_clicks,
        coalesce(other_post_clicks___profile__twitter__sprout_social, 0) as twitter_profile_other_post_clicks,
        coalesce(other_engagements___profile__twitter__sprout_social, 0) as twitter_profile_other_engagements,
        coalesce(net_follower_growth___profile__twitter__sprout_social, 0) as twitter_profile_net_follower_growth,
        -- Twitter Engagements = Likes + @Replies + Reposts + Post Link Clicks + Other Post Clicks + Other Engagements
        twitter_profile_likes
        + twitter_profile_comments
        + twitter_profile_reposts
        + twitter_profile_post_clicks
        + twitter_profile_other_post_clicks
        + twitter_profile_other_engagements as twitter_profile_engagements,

        -- Youtube
        coalesce(followers___profile__youtube__sprout_social, 0) as youtube_profile_followers,
        coalesce(net_follower_growth___profile__youtube__sprout_social, 0) as youtube_profile_net_follower_growth,

        -- Dates
        date::date as traffic_date
    from {{ source('sproutsocial', 'sproutsocial_profile_analytics') }}
)

select * from final
