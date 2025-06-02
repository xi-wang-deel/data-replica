# stg_deel_wiki__conversations

{% docs deel_wiki_conversations__conversation_id %}
ID of the Deel AI conversation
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
Timestamp when the conversation was created or initiated.
{% enddocs %}

{% docs deel_wiki_conversations__profile_type %}
the profile type of the user who starts the conversations
{% enddocs %}

{% docs deel_wiki_conversations__profile_id %}
the profile id of the user who starts the conversations
{% enddocs %}

{% docs deel_wiki_conversations__user_category %}
User category who initiated the conversation. // client, worker, deel_internal, chat_support_client, chat_support_worker, unknown (profile_type was added in Feb 2024 and there were no values before that. Unknown refers to a deel user could be a worker or client)
{% enddocs %}

{% docs deel_wiki_conversations__channel %}
Channel where the conversation was conducted. // slack integration, slack , zapier, app, chrome extension
{% enddocs %}

{% docs deel_wiki_conversations__worker_type %}
Type of the worker associated with the user profile.
{% enddocs %}