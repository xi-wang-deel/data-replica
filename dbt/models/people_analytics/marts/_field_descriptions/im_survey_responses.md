# im_survey_responses


{% docs im_survey_responses__unique_key %}
Primary key of the table. Composed by the 'worker_id', 'survey_id', 'answer_id', 'question_id'
{% enddocs %}

{% docs im_survey_responses__answer_type %}
The classification of the answer type submitted by a respondent. 
It is categorized as:
- "Text Response" if the respondent provided a non-empty written answer.
- "Multiple Choice" if they selected an option.
- "No Response" if no answer was given.
{% enddocs %}

{% docs im_survey_responses__response_length %}
The number of characters in the respondent's text answer. 
This is zero if the response was not a text-based answer or if it was empty.
{% enddocs %}