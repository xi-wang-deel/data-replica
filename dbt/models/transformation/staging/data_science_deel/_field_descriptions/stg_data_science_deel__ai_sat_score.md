# stg_data_science_deel__ai_sat_score

{% docs stg_data_science_deel__ai_sat_score__deel_ai_conversation_id %}
The unique identifier for the AI conversation associated with the support ticket evaluation. It can be null if the user escalated without using Deel AI.
{% enddocs %}

{% docs stg_data_science_deel__ai_sat_score__ticket_id %}
The unique identifier for the support ticket associated with the score.
{% enddocs %}

{% docs stg_data_science_deel__ai_sat_score__ticket_updated_at %}
The timestamp of the most recent update made to the ticket.
{% enddocs %}

{% docs stg_data_science_deel__ai_sat_score__final_score %}
The overall final AI-SAT score (1-5).
{% enddocs %}

{% docs stg_data_science_deel__ai_sat_score__total_cost %}
The total cost of generating the AI-SAT score.
{% enddocs %}

{% docs stg_data_science_deel__ai_sat_score__agent_communication_score %}
A score evaluating the quality of the agent's communication with the customer.
{% enddocs %}

{% docs stg_data_science_deel__ai_sat_score__agent_communication_reasoning %}
A brief explanation or rationale behind the agent communication score, providing insights into why the score was assigned.
{% enddocs %}

{% docs stg_data_science_deel__ai_sat_score__agent_communication_suggestions %}
Recommendations for improving agent communication, based on AI's analysis of the conversation.
{% enddocs %}

{% docs stg_data_science_deel__ai_sat_score__customer_sentiment_score %}
A score representing the sentiment of the customer during the interaction.
{% enddocs %}

{% docs stg_data_science_deel__ai_sat_score__customer_sentiment_reasoning %}
A detailed explanation of the customer sentiment score.
{% enddocs %}

{% docs stg_data_science_deel__ai_sat_score__customer_sentiment_suggestions %}
Suggestions for improving customer sentiment during future interactions, based on the AI's sentiment analysis.
{% enddocs %}

{% docs stg_data_science_deel__ai_sat_score__is_enduser_disconnected_reasoning %}
Indicates whether there is any evidence in the conversation that the end user disconnected or stopped responding prematurely. This reasoning is extracted from the conversation transcript and explains why the disconnection was or was not detected.
{% enddocs %}

{% docs stg_data_science_deel__ai_sat_score__is_escalated_by_agent_reasoning %}
Provides the reasoning behind whether the agent escalated the case. This includes references to the agent handing off the issue to a specialized or higher support team, which qualifies as an escalation.
{% enddocs %}

{% docs stg_data_science_deel__ai_sat_score__is_enduser_disconnected %}
Boolean flag indicating whether the end user disconnected or stopped responding before the conversation ended. A value of `true` means the user disengaged prematurely; `false` means the conversation ended naturally.
{% enddocs %}

{% docs stg_data_science_deel__ai_sat_score__is_escalated_by_agent %}
Boolean flag indicating whether the agent escalated the case to another team or support tier. A value of `true` means the agent handed the issue off to a specialized team; `false` means the agent handled the issue directly.
{% enddocs %}

{% docs stg_data_science_deel__ai_sat_score__operational_metrics_score %}
A score representing the operational efficiency of the support process.
{% enddocs %}

{% docs stg_data_science_deel__ai_sat_score__operational_metrics_reasoning %}
A detailed explanation of the operational metrics score, describing what factors contributed to the evaluation.
{% enddocs %}

{% docs stg_data_science_deel__ai_sat_score__operational_metrics_suggestions %}
Recommendations for improving operational metrics, focusing on efficiency improvements in the support process.
{% enddocs %}

{% docs stg_data_science_deel__ai_sat_score__resolution_score %}
A score evaluating the effectiveness of the resolution provided to the user.
{% enddocs %}

{% docs stg_data_science_deel__ai_sat_score__resolution_reasoning %}
A detailed explanation of the resolution score.
{% enddocs %}

{% docs stg_data_science_deel__ai_sat_score__resolution_suggestions %}
Suggestions for improving the resolution process.
{% enddocs %}
