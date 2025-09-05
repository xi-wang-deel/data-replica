view: social_marketing_platforms_performance {
  sql_table_name:
  -- if dev -- dev_analytics.marketing.social_marketing_platforms_performance
  -- if prod -- analytics.marketing.social_marketing_platforms_performance
  ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'NILAY_TURMEN' ;;
## Created date:04/09/25;;
## Updated date:04/09/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

  dimension: unique_key {
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique key of the model."
  }

  dimension: platform_source {
    type: string
    sql: ${TABLE}.platform_source ;;
    description: "The social network from which the data originated. Supported networks: instagram, facebook, tiktok, twitter, youtube, linkedin"
  }

  dimension_group: traffic {
    type: time
    timeframes: [date, day_of_week, week, month, quarter, year]
    sql: ${TABLE}.traffic_date ;;
    description: "Date for which metrics are reported."
  }

  dimension: post_id {
    type: string
    sql: ${TABLE}.post_id ;;
    description: "Sprout Social GUID that uniquely identifies the post."
  }

  dimension: post_type {
    type: string
    sql: ${TABLE}.post_type ;;
    description: "Uniquely identifies the social network and type of message this is."
  }

  dimension: post_category {
    type: string
    sql: ${TABLE}.post_category ;;
    description: "A unified version of post_type; names are not network specific."
  }

  dimension: post_content_category {
    type: string
    sql: ${TABLE}.post_content_category ;;
    description: "Unified categorization of the content. The hierarchy is album, video, photo, link, poll or text."
  }

  dimension: post_tag_type {
    type: string
    sql: ${TABLE}.post_tag_type ;;
    description: "The type of tag such as campaign or label."
  }

  dimension: post_tag {
    type: string
    sql: ${TABLE}.post_tag ;;
    description: "The text of the tag, such as name of the campaing when the tag is a campaign."
  }


# When tags selected, use tag-level metrics to accurately reflect without double-counting; otherwise, default to the post-level.

  dimension: has_tag {
    hidden: yes
    type: yesno
    sql: {% if post_tag._is_selected or post_tag._is_filtered or post_tag_type._is_selected or post_tag_type._is_filtered%}
          true
        {% else %}
          false
        {% endif %} ;;
  }

##################
#----MEASURES----#
##################

  measure: posts {
    type: count_distinct
    group_label: "Post Metrics"
    label: "# Posts"
    sql: ${TABLE}.post_id ;;
    description: "The total number of posts."
    value_format_name: decimal_0
  }

  measure: profile_impressions {
    type: sum
    group_label: "Profile Metrics"
    label: "# Profile Impressions"
    sql: ${TABLE}.profile_impressions ;;
    description: "The total number of impressions associated with the specified social network profile."
    value_format_name: decimal_0
  }

  measure: profile_organic_impressions {
    type: sum
    group_label: "Profile Metrics"
    label: "# Profile Organic Impressions"
    sql: ${TABLE}.profile_organic_impressions ;;
    description: "The number of organic impressions associated with the specified social network profile."
    value_format_name: decimal_0
  }

  measure: profile_paid_impressions {
    type: sum
    group_label: "Profile Metrics"
    label: "# Profile Paid Impressions"
    sql: ${TABLE}.profile_paid_impressions ;;
    description: "The number of paid impressions associated with the specified social network profile."
    value_format_name: decimal_0
  }

  measure: profile_engagements {
    type: sum
    group_label: "Profile Metrics"
    label: "# Profile Engagements"
    sql: ${TABLE}.profile_engagements ;;
    description: "The number of engagements associated with the specified social network profile, defined as in https://api.sproutsocial.com/docs/."
    value_format_name: decimal_0
  }

  measure: profile_net_follower_growth {
    type: sum
    group_label: "Profile Metrics"
    label: "# Profile Net Follower Growth"
    sql: ${TABLE}.profile_net_follower_growth ;;
    description: "The number of net follower growth associated with the specified social network profile."
    value_format_name: decimal_0
  }

  measure: profile_reactions {
    type: sum
    group_label: "Profile Metrics"
    label: "# Profile Reactions"
    sql: ${TABLE}.profile_reactions ;;
    description: "The number of reactions associated with the specified social network profile."
    value_format_name: decimal_0
  }

  measure: profile_comments {
    type: sum
    group_label: "Profile Metrics"
    label: "# Profile Comments"
    sql: ${TABLE}.profile_comments ;;
    description: "The number of comments associated with the specified social network profile."
    value_format_name: decimal_0
  }

  measure: profile_likes {
    type: sum
    group_label: "Profile Metrics"
    label: "# Profile Likes"
    sql: ${TABLE}.profile_likes ;;
    description: "The number of likes associated with the specified social network profile."
    value_format_name: decimal_0
  }

  measure: profile_saves {
    type: sum
    group_label: "Profile Metrics"
    label: "# Profile Saves"
    sql: ${TABLE}.profile_saves ;;
    description: "The number of saves associated with the specified social network profile."
    value_format_name: decimal_0
  }

  measure: profile_story_replies {
    type: sum
    group_label: "Profile Metrics"
    label: "# Profile Story Replies"
    sql: ${TABLE}.profile_story_replies ;;
    description: "The number of story replies associated with the specified social network profile."
    value_format_name: decimal_0
  }

  measure: profile_engagement_rate {
    type: number
    group_label: "Profile Metrics"
    label: "% Profile Engagement Rate"
    sql: nullif(${profile_engagements}, 0) / nullif(${profile_impressions}, 0) ;;
    description: "The % of engagement rate per impression."
    value_format_name: decimal_2
  }

  measure: post_tag_impressions {
    type: sum
    hidden: yes
    group_label: "Post Tag Metrics"
    label: "# Post Tag Impressions"
    sql: ${TABLE}.post_tag_impressions ;;
    description: "The total number of impressions associated with the specified social network post tag."
    value_format_name: decimal_0
  }

  measure: post_impressions_non_additive {
    type: sum
    hidden: yes
    group_label: "Post Metrics"
    label: "# Post Impressions"
    sql: ${TABLE}.post_impressions ;;
    description: "The total number of impressions associated with the specified social network post."
    value_format_name: decimal_0
  }

  measure: post_impressions {
    type: number
    group_label: "Post Metrics"
    label: "# Post Impressions"
    sql: case when ${has_tag} then ${post_tag_impressions} else ${post_impressions_non_additive} end ;;
    description: "The number of impressions associated with the specified social network post."
    value_format_name: decimal_0
  }

  measure: post_organic_impressions_non_additive {
    type: sum
    hidden: yes
    group_label: "Post Metrics"
    label: "# Post Organic Impressions"
    sql: ${TABLE}.post_organic_impressions ;;
    description: "The number of organic impressions associated with the specified social network post."
    value_format_name: decimal_0
  }

  measure: post_tag_organic_impressions {
    type: sum
    hidden: yes
    group_label: "Post Tag Metrics"
    label: "# Post Tag Organic Impressions"
    sql: ${TABLE}.post_tag_organic_impressions ;;
    description: "The number of organic impressions associated with the specified social network post tag."
    value_format_name: decimal_0
  }

  measure: post_organic_impressions {
    type: number
    group_label: "Post Metrics"
    label: "# Post Organic Impressions"
    sql: case when ${has_tag} then ${post_tag_organic_impressions} else ${post_organic_impressions_non_additive} end ;;
    description: "The number of organic impressions associated with the specified social network post."
    value_format_name: decimal_0
  }

  measure: post_paid_impressions_non_additive {
    type: sum
    hidden: yes
    group_label: "Post Metrics"
    label: "# Post Paid Impressions"
    sql: ${TABLE}.post_paid_impressions ;;
    description: "The number of paid impressions associated with the specified social network post."
    value_format_name: decimal_0
  }

  measure: post_tag_paid_impressions {
    type: sum
    hidden: yes
    group_label: "Post Tag Metrics"
    label: "# Post Tag Paid Impressions"
    sql: ${TABLE}.post_tag_paid_impressions ;;
    description: "The number of paid impressions associated with the specified social network post tag."
    value_format_name: decimal_0
  }

  measure: post_paid_impressions {
    type: number
    group_label: "Post Metrics"
    label: "# Post Organic Impressions"
    sql: case when ${has_tag} then ${post_tag_paid_impressions} else ${post_paid_impressions_non_additive} end ;;
    description: "The number of paid impressions associated with the specified social network post."
    value_format_name: decimal_0
  }

  measure: post_engagements_non_additive {
    type: sum
    hidden: yes
    group_label: "Post Metrics"
    label: "# Post Engagements"
    sql: ${TABLE}.post_engagements ;;
    description: "The number of engagements associated with the specified social network post, defined as in https://api.sproutsocial.com/docs/."
    value_format_name: decimal_0
  }

  measure: post_tag_engagements {
    type: sum
    hidden: yes
    group_label: "Post Tag Metrics"
    label: "# Post Tag Engagements"
    sql: ${TABLE}.post_tag_engagements ;;
    description: "The number tag of engagements associated with the specified social network post, defined as in https://api.sproutsocial.com/docs/."
    value_format_name: decimal_0
  }

  measure: post_engagements {
    type: number
    group_label: "Post Metrics"
    label: "# Post Engagements"
    sql: case when ${has_tag} then ${post_tag_engagements} else ${post_engagements_non_additive} end ;;
    description: "The number tag of engagements associated with the specified social network post."
    value_format_name: decimal_0
  }

  measure: post_reactions_non_additive {
    type: sum
    hidden: yes
    group_label: "Post Metrics"
    label: "# Post Reactions"
    sql: ${TABLE}.post_reactions ;;
    description: "The number of reactions associated with the specified social network post."
    value_format_name: decimal_0
  }

  measure: post_tag_reactions {
    type: sum
    hidden: yes
    group_label: "Post Tag Metrics"
    label: "# Post Tag Reactions"
    sql: ${TABLE}.post_tag_reactions ;;
    description: "The number of reactions associated with the specified social network post tag."
    value_format_name: decimal_0
  }

  measure: post_reactions {
    type: number
    group_label: "Post Metrics"
    label: "# Post Reactions"
    sql: case when ${has_tag} then ${post_tag_reactions} else ${post_reactions_non_additive} end ;;
    description: "The number of reactions associated with the specified social network post."
    value_format_name: decimal_0
  }

  measure: post_comments_non_additive {
    type: sum
    hidden: yes
    group_label: "Post Metrics"
    label: "# Post Comments"
    sql: ${TABLE}.post_comments ;;
    description: "The number of comments associated with the specified social network post."
    value_format_name: decimal_0
  }

  measure: post_tag_comments {
    type: sum
    hidden: yes
    group_label: "Post Tag Metrics"
    label: "# Post Tag Comments"
    sql: ${TABLE}.post_tag_comments ;;
    description: "The number of comments associated with the specified social network post tag."
    value_format_name: decimal_0
  }

  measure: post_comments {
    type: number
    group_label: "Post Metrics"
    label: "# Post Comments"
    sql: case when ${has_tag} then ${post_tag_comments} else ${post_comments_non_additive} end ;;
    description: "The number of comments associated with the specified social network post."
    value_format_name: decimal_0
  }

  measure: post_likes_non_additive {
    type: sum
    hidden: yes
    group_label: "Post Metrics"
    label: "# Post Likes"
    sql: ${TABLE}.post_likes ;;
    description: "The number of likes associated with the specified social network post."
    value_format_name: decimal_0
  }

  measure: post_tag_likes {
    type: sum
    hidden: yes
    group_label: "Post Tag Metrics"
    label: "# Post Tag Likes"
    sql: ${TABLE}.post_tag_likes ;;
    description: "The number of likes associated with the specified social network post tag."
    value_format_name: decimal_0
  }

  measure: post_likes {
    type: number
    group_label: "Post Metrics"
    label: "# Post Likes"
    sql: case when ${has_tag} then ${post_tag_likes} else ${post_likes_non_additive} end ;;
    description: "The number of likes associated with the specified social network post."
    value_format_name: decimal_0
  }

  measure: post_dislikes_non_additive {
    type: sum
    hidden: yes
    group_label: "Post Metrics"
    label: "# Post Dislikes"
    sql: ${TABLE}.post_dislikes ;;
    description: "The number of dislikes associated with the specified social network post."
    value_format_name: decimal_0
  }

  measure: post_tag_dislikes {
    type: sum
    hidden: yes
    group_label: "Post Tag Metrics"
    label: "# Post Tag Dislikes"
    sql: ${TABLE}.post_tag_dislikes ;;
    description: "The number of dislikes associated with the specified social network post tag."
    value_format_name: decimal_0
  }

  measure: post_dislikes {
    type: number
    group_label: "Post Metrics"
    label: "# Post Dislikes"
    sql: case when ${has_tag} then ${post_tag_dislikes} else ${post_dislikes_non_additive} end ;;
    description: "The number of dislikes associated with the specified social network post."
    value_format_name: decimal_0
  }

  measure: post_saves_non_additive {
    type: sum
    hidden: yes
    group_label: "Post Metrics"
    label: "# Post Saves"
    sql: ${TABLE}.post_saves ;;
    description: "The number of saves associated with the specified social network post."
    value_format_name: decimal_0
  }

  measure: post_tag_saves {
    type: sum
    hidden: yes
    group_label: "Post Tag Metrics"
    label: "# Post Tag Saves"
    sql: ${TABLE}.post_tag_saves ;;
    description: "The number of saves associated with the specified social network post tag."
    value_format_name: decimal_0
  }

  measure: post_saves {
    type: number
    group_label: "Post Metrics"
    label: "# Post Saves"
    sql: case when ${has_tag} then ${post_tag_saves} else ${post_saves_non_additive} end ;;
    description: "The number of saves associated with the specified social network post."
    value_format_name: decimal_0
  }

  measure: post_story_replies_non_additive {
    type: sum
    hidden: yes
    group_label: "Post Metrics"
    label: "# Post Story Replies"
    sql: ${TABLE}.post_story_replies ;;
    description: "The number of story replies associated with the specified social network post."
    value_format_name: decimal_0
  }

  measure: post_tag_story_replies {
    type: sum
    hidden: yes
    group_label: "Post Tag Metrics"
    label: "# Post Tag Story Replies"
    sql: ${TABLE}.post_tag_story_replies ;;
    description: "The number of story replies associated with the specified social network post tag."
    value_format_name: decimal_0
  }

  measure: post_story_replies {
    type: number
    group_label: "Post Metrics"
    label: "# Post Story Replies"
    sql: case when ${has_tag} then ${post_tag_story_replies} else ${post_story_replies_non_additive} end ;;
    description: "The number of story replies associated with the specified social network post."
    value_format_name: decimal_0
  }

  measure: post_clicks_non_additive {
    type: sum
    hidden: yes
    group_label: "Post Metrics"
    label: "# Post Clicks"
    sql: ${TABLE}.post_clicks ;;
    description: "The number of post link clicks associated with the specified social network post."
    value_format_name: decimal_0
  }

  measure: post_tag_clicks {
    type: sum
    hidden: yes
    group_label: "Post Tag Metrics"
    label: "# Post Tag Clicks"
    sql: ${TABLE}.post_tag_clicks ;;
    description: "The number of post link clicks associated with the specified social network post tag."
    value_format_name: decimal_0
  }

  measure: post_clicks {
    type: number
    group_label: "Post Metrics"
    label: "# Post Clicks"
    sql: case when ${has_tag} then ${post_tag_clicks} else ${post_clicks_non_additive} end ;;
    description: "The number of clicks associated with the specified social network post."
    value_format_name: decimal_0
  }

  measure: post_video_views_non_additive {
    type: sum
    hidden: yes
    group_label: "Post Metrics"
    label: "# Post Video Views"
    sql: ${TABLE}.post_video_views ;;
    description: "The total number of video views associated with the specified social network post."
    value_format_name: decimal_0
  }

  measure: post_tag_video_views {
    type: sum
    hidden: yes
    group_label: "Post Tag Metrics"
    label: "# Post Tag Video Views"
    sql: ${TABLE}.post_tag_video_views ;;
    description: "The total number of video views associated with the specified social network post tag."
    value_format_name: decimal_0
  }

  measure: post_video_views {
    type: number
    group_label: "Post Metrics"
    label: "# Post Video Views"
    sql: case when ${has_tag} then ${post_tag_video_views} else ${post_video_views_non_additive} end ;;
    description: "The number of video views associated with the specified social network post."
    value_format_name: decimal_0
  }

  measure: post_paid_video_views_non_additive {
    type: sum
    hidden: yes
    group_label: "Post Metrics"
    label: "# Post Paid Video Views"
    sql: ${TABLE}.post_paid_video_views ;;
    description: "The number of paid video views associated with the specified social network post."
    value_format_name: decimal_0
  }

  measure: post_tag_paid_video_views {
    type: sum
    hidden: yes
    group_label: "Post Tag Metrics"
    label: "# Post Tag Paid Video Views"
    sql: ${TABLE}.post_tag_paid_video_views ;;
    description: "The number of paid video views associated with the specified social network post tag."
    value_format_name: decimal_0
  }

  measure: post_paid_video_views {
    type: number
    group_label: "Post Metrics"
    label: "# Post Paid Video Views"
    sql: case when ${has_tag} then ${post_tag_paid_video_views} else ${post_paid_video_views_non_additive} end ;;
    description: "The number of paid video views associated with the specified social network post."
    value_format_name: decimal_0
  }

  measure: post_organic_video_views_non_additive {
    type: sum
    hidden: yes
    group_label: "Post Metrics"
    label: "# Post Organic Video Views"
    sql: ${TABLE}.post_organic_video_views ;;
    description: "The number of organic video views associated with the specified social network post."
    value_format_name: decimal_0
  }

  measure: post_tag_organic_video_views {
    type: sum
    hidden: yes
    group_label: "Post Tag Metrics"
    label: "# Post Tag Organic Video Views"
    sql: ${TABLE}.post_tag_organic_video_views ;;
    description: "The number of organic video views associated with the specified social network post tag."
    value_format_name: decimal_0
  }

  measure: post_organic_video_views {
    type: number
    group_label: "Post Metrics"
    label: "# Post Organic Video Views"
    sql: case when ${has_tag} then ${post_tag_organic_video_views} else ${post_organic_video_views_non_additive} end ;;
    description: "The number of organic video views associated with the specified social network post."
    value_format_name: decimal_0
  }

  measure: post_subscribers_gained_non_additive {
    type: sum
    hidden: yes
    group_label: "Post Metrics"
    label: "# Post Subscribers Gained"
    sql: ${TABLE}.post_subscribers_gained ;;
    description: "The number of subscribers gained attributable to the specified social network post."
    value_format_name: decimal_0
  }

  measure: post_tag_subscribers_gained {
    type: sum
    hidden: yes
    group_label: "Post Tag Metrics"
    label: "# Post Tag Subscribers Gained"
    sql: ${TABLE}.post_tag_subscribers_gained ;;
    description: "The number of subscribers gained attributable to the specified social network post tag."
    value_format_name: decimal_0
  }

  measure: post_subscribers_gained {
    type: number
    group_label: "Post Metrics"
    label: "# Post Subscribers Gained"
    sql: case when ${has_tag} then ${post_tag_subscribers_gained} else ${post_subscribers_gained_non_additive} end ;;
    description: "The number of subscribers gained attributable to the specified social network post."
    value_format_name: decimal_0
  }

  measure: post_engagement_rate {
    type: number
    group_label: "Post Metrics"
    label: "% Post Engagement Rate"
    sql: nullif(${post_engagements}, 0) / nullif(${post_impressions}, 0) ;;
    description: "The % of engagement rate per impression."
    value_format_name: decimal_2
  }

}
