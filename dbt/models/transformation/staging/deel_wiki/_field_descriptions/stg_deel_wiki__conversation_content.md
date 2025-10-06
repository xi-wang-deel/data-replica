# stg_deel_wiki__conversation_content

{% docs deel_wiki_conversation_content__conversation_content_id %}
ID of the conversation content.
{% enddocs %}

{% docs deel_wiki_conversation_content__conversation_id %}
ID of the Deel AI conversation.
{% enddocs %}

{% docs deel_wiki_conversation_content__feedback %}
Feedback by the user.
{% enddocs %}

{% docs deel_wiki_conversation_content__question %}
Question from the user.
{% enddocs %}

{% docs deel_wiki_conversation_content__answer %}
Answer from AI.
{% enddocs %}

{% docs deel_wiki_conversation_content__feedback_type %}
Type of feedback
{% enddocs %}

{% docs deel_wiki_conversation_content__feedback_group %}
The feedback group of the answer e.g. amazing, not_enough_details , irrelevant , no_answer etc.
{% enddocs %}

{% docs deel_wiki_conversation_content__resolution %}
Final resolution of the answer.
{% enddocs %}

{% docs deel_wiki_conversation_content__status %}
Status of the feedback e.g. open, in_progress, resolved, dismissed or pending.
{% enddocs %}

{% docs deel_wiki_conversation_content__answer_type %}
Type of answer from AI, e.g. salary_insights, employer_cost, worker_info etc.
{% enddocs %}

{% docs deel_wiki_conversation_content__gpt_type %}
Gpt type used to generate the answer.
{% enddocs %}

{% docs deel_wiki_conversation_content__ai_type %}
AI type used to generate the answer, e.g. default, follow_up, gpt, greeting, etc
{% enddocs %}

{% docs deel_wiki_conversation_content__feedback_score %}
User feedback score given for provided answer, from 1 to 4.
{% enddocs %}

{% docs deel_wiki_conversation_content__feedback_last_response_time %}
Time in milliseconds since last feedback response.
{% enddocs %}

{% docs deel_wiki_conversation_content__feedback_total_response_time%}
Total time took in milliseconds for feedback response.
{% enddocs %}

{% docs deel_wiki_conversation_content__feedback_close_time %}
Time took in milliseconds to close the feedback.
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
Timestamp when the message is created in a conversation.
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

{% docs deel_wiki_conversation_content__escalation_score %}
Numeric score indicating the likelihood of escalation to an agent for a conversation message.
{% enddocs %}

{% docs deel_wiki_conversation_content__escalation_score_status %}
Classification of escalation based on escalation score thresholds.
{% enddocs %}

{% docs deel_wiki_conversation_content__metadata %}
Metadata of the conversation message.
{% enddocs %}

{% docs deel_wiki_conversation_content__deel_kb_pages %}
Deel Knowledge Base pages used when providing the answer.
{% enddocs %}

{% docs stg_deel_wiki_conversation_content__message_type %}
Labels each message as 'ai' or 'agent', using a conversation-level bypass flag or fallback rules when no AI answer exists.
{% enddocs %}

{% docs stg_deel_wiki_conversation_content__is_ai_bypassed %}
Flags if the conversation skipped AI entirely and went straight to an agent.
{% enddocs %}

{% docs deel_wiki_conversation_content__is_agent %}
Flags if the message is associated with an agent.
{% enddocs %}

{% docs deel_wiki_conversation_content__agent_email %}
Email of the agent.
{% enddocs %}

{% docs deel_wiki_conversation_content__agent_name %}
Name of the agent.
{% enddocs %}

{% docs deel_wiki_conversation_content__is_negative_feedback %}
Flags if the feedback is negative.
{% enddocs %}

{% docs deel_wiki_conversation_content__is_difm %}
Flags if the conversation is associated with a "do it for me" workflow, allowing AI to take actions for the user.
{% enddocs %}

{% docs deel_wiki_conversation_content__difm_workflow %}
Name of the "do it for me" workflow.
{% enddocs %}

{% docs deel_wiki_conversation_content__is_pre_canned %}
Flags if the conversation is pre-canned; a hard-coded reply based on certain criteria on the questions.
{% enddocs %}

{% docs deel_wiki_conversation_content__is_urgent_escalation %}
Indicates if the conversation requires urgent escalation.
{% enddocs %}

{% docs deel_wiki_conversation_content__is_repetitive_escalation %}
Flags escalations due to repetition or unproductive conversation.
{% enddocs %}

{% docs stg_deel_wiki__conversation_content__has_attachment %}
True if the message includes an attachment.
{% enddocs %}

{% docs stg_deel_wiki__conversation_content__is_long_process_request %}
True if the message relates to an immigration or long process request.
{% enddocs %}

{% docs stg_deel_wiki__conversation_content__tool_name %}
Name of the tool used to generate the answer.
{% enddocs %}
