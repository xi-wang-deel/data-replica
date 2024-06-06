# stg_deel_wiki__conversation_content

{% docs deel_wiki_conversation_content__conversation_content_id %}
PK of the table
{% enddocs %}

{% docs deel_wiki_conversation_content__conversation_id %}
Id of the conversations, link to the conversations table
{% enddocs %}

{% docs deel_wiki_conversation_content__feedback %}
Feedback text
{% enddocs %}

{% docs deel_wiki_conversation_content__question %}
Question text
{% enddocs %}

{% docs deel_wiki_conversation_content__answer %}
Answer text
{% enddocs %}

{% docs deel_wiki_conversation_content__feedback_type %}
Type of feedback
{% enddocs %}

{% docs deel_wiki_conversation_content__feedback_group %}
feedback options: amazing, not_enough_details , irrelevant , no_answer
{% enddocs %}

{% docs deel_wiki_conversation_content__resolution %}
Current resolution of the state
{% enddocs %}

{% docs deel_wiki_conversation_content__status %}
Status of the conversation
{% enddocs %}

{% docs deel_wiki_conversation_content__answer_type %}
Type of answer given
{% enddocs %}

{% docs deel_wiki_conversation_content__gpt_type %}
Gpt type to answer the question
{% enddocs %}

{% docs deel_wiki_conversation_content__ai_type %}
AI type to answer the question: default, follow_up, gpt, greeting, etc
{% enddocs %}

{% docs deel_wiki_conversation_content__feedback_score %}
Score given for provided answer
{% enddocs %}

{% docs deel_wiki_conversation_content__feedback_last_response_time %}
Time since last feedback response
{% enddocs %}

{% docs deel_wiki_conversation_content__feedback_total_response_time%}
Total time for feedback response
{% enddocs %}

{% docs deel_wiki_conversation_content__feedback_close_time %}
Time to close the feedback
{% enddocs %}

{% docs deel_wiki_conversation_content__routing_cost %}
cost for routing the conversation answer in USD
{% enddocs %}

{% docs deel_wiki_conversation_content__answer_generation_cost %}
cost for generating the conversation answer in USD
{% enddocs %}

{% docs deel_wiki_conversation_content__cost_per_query %}
Cost per query based on routing cost and answer_generation cost in USD. The query refers to the conversation content (question/answer pair).
{% enddocs %}

{% docs deel_wiki_conversation_content__reviewed %}
Whether the feedback is reviewed
{% enddocs %}

{% docs deel_wiki_conversation_content__is_answered %}
Whether the question is answered
{% enddocs %}

{% docs deel_wiki_conversation_content__is_advanced %}
Whether the user chose to use advanced ai model (gpt 4) and quick ai model (gpt 3.5)
{% enddocs %}

{% docs deel_wiki_conversation_content__is_cached %}
Whether the question is cached and has been asked before
{% enddocs %}

{% docs deel_wiki_conversation_content__feedback_opened_at %}
Timestamp when feedback is given (score or feedback group)
{% enddocs %}

{% docs deel_wiki_conversation_content__created_at %}
Timestamp when the conversation is created
{% enddocs %}

{% docs deel_wiki_conversation_content__slack_message_sent_at %}
Timestamp when the slack message is sent
{% enddocs %}

{% docs deel_wiki_conversation_content__feedback_review_resolved_at %}
timestamp when feedback review is resolved
{% enddocs %}

{% docs deel_wiki_conversation_content__feedback_review_started_at %}
timestamp when feedback review is started
{% enddocs %}

{% docs deel_wiki_conversation_content__feedback_review_closed_at %}
timestamp when feedback review is closed
{% enddocs %}

# stg_deel_wiki__conversations

{% docs deel_wiki_conversations__conversation_id %}
PK of the table
{% enddocs %}

{% docs deel_wiki_conversations__organization_id %}
Id of the organization
{% enddocs %}

{% docs deel_wiki_conversations__user_type %}
Specifies the type of user (eg. deel internal user)
{% enddocs %}

{% docs deel_wiki_conversations__title %}
Title of the conversation
{% enddocs %}

{% docs deel_wiki_conversations__user_ref %}
Reference to the user id
{% enddocs %}

{% docs deel_wiki_conversations__user_email %}
Email of the user
{% enddocs %} 

{% docs deel_wiki_conversations__created_at %}
Timestamp when the conversation was created
{% enddocs %}

{% docs deel_wiki_conversations__profile_type %}
the profile type of the user who starts the conversations
{% enddocs %}

{% docs deel_wiki_conversations__profile_id %}
the profile id of the user who starts the conversations
{% enddocs %}

{% docs deel_wiki_conversations__user_category %}
User category who initiated the conversation. // client, worker, deel_internal, unknown (profile_type was added in Feb 2024 and there were no values before that. Unknown refers to a deel user could be a worker or client)
{% enddocs %}

{% docs deel_wiki_conversations__channel %}
Channel where the conversation was conducted. // slack integration, slack , zapier, app
{% enddocs %}

{% docs deel_wiki_conversations__worker_type %}
Type of the worker associated with the user profile.
{% enddocs %}

 # stg_deel_wiki__groups

{% docs stg_deel_wiki__groups__group_id %}
Group table Primary key
{% enddocs %}

{% docs stg_deel_wiki__groups__group_name %}
Group name
{% enddocs %}

{% docs stg_deel_wiki__groups__group_page_rules %}
Json with group rules in wiki
{% enddocs %}

{% docs stg_deel_wiki__groups__group_permissions %}
Json with group permission in wiki
{% enddocs %}

{% docs stg_deel_wiki__groups__group_created_at %}
Group creation timestamp
{% enddocs %}

{% docs stg_deel_wiki__groups__group_updated_at %}
Group update timestamp
{% enddocs %}

{% docs stg_deel_wiki__groups___fivetran_synced %}
Fivetran sync timestamp
{% enddocs %}

# stg_deel_wiki__page_views

{% docs stg_deel_wiki__page_views__page_id %}
Page ID link to pages tables
{% enddocs %}

{% docs stg_deel_wiki__page_views__page_view_id %}
Table Primary Key
{% enddocs %}

{% docs stg_deel_wiki__page_views__user_id %}
User ID link to users table
{% enddocs %}

{% docs stg_deel_wiki__page_views__total_user_page_views_in_admin %}
Total aggregated page views in admin for the user
{% enddocs %}

{% docs stg_deel_wiki__page_views__total_user_page_views_in_extension %}
Total aggregated page views in browser extension for the user
{% enddocs %}

{% docs stg_deel_wiki__page_views__total_user_page_views_in_wiki %}
Total aggregated page views in wiki for the user
{% enddocs %}

{% docs stg_deel_wiki__page_views__last_viewed_by_user_at %}
User page last time view timestamp
{% enddocs %}

{% docs stg_deel_wiki__page_views___fivetran_synced %}
Fivetran sync timestamp
{% enddocs %}


 # stg_deel_wiki__pages

{% docs stg_deel_wiki__pages__page_author_id %}
User who is indicated as the author of the page
{% enddocs %}

{% docs stg_deel_wiki__pages__page_creator_id %}
User who created the page
{% enddocs %}

{% docs stg_deel_wiki__pages__page_deleted_by_user_id %}
User who deleted the page
{% enddocs %}

{% docs stg_deel_wiki__pages__page_id %}
Table Primary Key
{% enddocs %}

{% docs stg_deel_wiki__pages__page_owner_group_id %}
User group who owns the page
{% enddocs %}

{% docs stg_deel_wiki__pages__page_owner_id %}
User who owns the page
{% enddocs %}

{% docs stg_deel_wiki__pages__is_page_private %}
True if page is private
{% enddocs %}

{% docs stg_deel_wiki__pages__is_page_published %}
True if page is published
{% enddocs %}

{% docs stg_deel_wiki__pages__is_page_deleted %}
True if page is deleted
{% enddocs %}

{% docs stg_deel_wiki__pages__is_page_scraping_prevented %}
True if scraping is forbidden
{% enddocs %}

{% docs stg_deel_wiki__pages__page_content %}
All page rendered text content
{% enddocs %}

{% docs stg_deel_wiki__pages__page_content_type %}
Page content Type (i.e: html, markdown, etc)
{% enddocs %}

{% docs stg_deel_wiki__pages__page_description %}
Page description
{% enddocs %}

{% docs stg_deel_wiki__pages__page_editor_key %}
Page editor Key
{% enddocs %}

{% docs stg_deel_wiki__pages__page_hash %}
Page Hash
{% enddocs %}

{% docs stg_deel_wiki__pages__page_html_render %}
Page HTML Render
{% enddocs %}

{% docs stg_deel_wiki__pages__page_locale_code %}
Page Locale Code
{% enddocs %}

{% docs stg_deel_wiki__pages__page_path %}
Page html path
{% enddocs %}

{% docs stg_deel_wiki__pages__page_title %}
Page title
{% enddocs %}

{% docs stg_deel_wiki__pages__total_page_views %}
Total aggregated page views
{% enddocs %}

{% docs stg_deel_wiki__pages__page_deleted_at %}
Page deleted timestamp
{% enddocs %}

{% docs stg_deel_wiki__pages__page_publish_end_date %}
Page publish end date timestamp
{% enddocs %}

{% docs stg_deel_wiki__pages__page_publish_start_date %}
Page publish start date timestamp
{% enddocs %}

{% docs stg_deel_wiki__pages__page_created_at %}
Page creation timestamp 
{% enddocs %}

{% docs stg_deel_wiki__pages__page_updated_at %}
Page update timestamp
{% enddocs %}

{% docs stg_deel_wiki__pages___fivetran_synced %}
Fivetran sync timestamp
{% enddocs %}



 # stg_deel_wiki__pages

{% docs stg_deel_wiki__pages_tags__page_tag_id %}
Primary Key for table
{% enddocs %}

{% docs stg_deel_wiki__pages_tags__page_id %}
Link to Pages table
{% enddocs %}

{% docs stg_deel_wiki__pages_tags__tag_id %}
Link to Tags Table
{% enddocs %}

{% docs stg_deel_wiki__pages_tags___fivetran_synced %}
Fivetran sync timestamp
{% enddocs %}


# stg_deel_wiki__tags

{% docs stg_deel_wiki__tags__tag_id %}
Table Primary Key
{% enddocs %}

{% docs stg_deel_wiki__tags__category_id %}
Link to Category Table
{% enddocs %}

{% docs stg_deel_wiki__tags__tag %}
Tag value
{% enddocs %}

{% docs stg_deel_wiki__tags__tag_title %}
Tag value name
{% enddocs %}

{% docs stg_deel_wiki__tags__is_enabled_in_feedbacks %}
True if tag is enabled for page feedback
{% enddocs %}

{% docs stg_deel_wiki__tags__created_at %}
Tag creation timestamp
{% enddocs %}

{% docs stg_deel_wiki__tags__updated_at %}
Tag update timestamp
{% enddocs %}

{% docs stg_deel_wiki__tags___fivetran_synced %}
Fivetran sync timestamp
{% enddocs %}
 


 # stg_deel_wiki__user_groups

{% docs stg_deel_wiki__user_groups__group_id %}
Group linked to a specific user ID
{% enddocs %}

{% docs stg_deel_wiki__user_groups__user_group_id %}
Table Primary Key
{% enddocs %}

{% docs stg_deel_wiki__user_groups__user_id %}
User ID linked to a specific group ID
{% enddocs %}

{% docs stg_deel_wiki__user_groups___fivetran_synced %}
Fivetran sync timestamp
{% enddocs %}


# stg_deel_wiki__users

{% docs stg_deel_wiki__users__provider_id %}
Provider ID linked to the user
{% enddocs %}

{% docs stg_deel_wiki__users__user_id %}
User table primary key
{% enddocs %}

{% docs stg_deel_wiki__users__provider_key %}
Provider Key identifier
{% enddocs %}

{% docs stg_deel_wiki__users__user_email %}
User email
{% enddocs %}

{% docs stg_deel_wiki__users__user_name %}
User Name
{% enddocs %}

{% docs stg_deel_wiki__users__user_created_at %}
User creation timestamp
{% enddocs %}

{% docs stg_deel_wiki__users__user_last_login_at %}
User last login timestamp
{% enddocs %}

{% docs stg_deel_wiki__users__user_updated_at %}
User update timestamp
{% enddocs %}

{% docs stg_deel_wiki__users___fivetran_synced %}
Fivetran sync timestamp 
{% enddocs %}


# stg_deel_wiki__conversation_tags

{% docs stg_deel_wiki__conversation_tags__business_lines %}
Business lines associated with the conversation content.
{% enddocs %}

{% docs stg_deel_wiki__conversation_tags__items_in_interest %}
A list of interests associated with the conversation content.
{% enddocs %}

{% docs stg_deel_wiki__conversation_tags__country_codes %}
Country codes associated with the conversation content.
{% enddocs %}

{% docs stg_deel_wiki__conversation_tags__is_tagged %}
Flag whether the conversation content is tagged.
{% enddocs %}
