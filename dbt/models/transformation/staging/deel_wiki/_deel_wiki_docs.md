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
