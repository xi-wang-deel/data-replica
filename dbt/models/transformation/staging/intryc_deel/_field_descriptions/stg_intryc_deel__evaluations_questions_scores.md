# stg_intryc_deel__evaluations_questions_scores

{% docs stg_intryc_deel__evaluations_questions_scores__evaluation_id %}
Unique identifier that links the question score to a specific evaluation. This ID ensures that each question score is correctly associated with its parent evaluation.
{% enddocs %}

{% docs stg_intryc_deel__evaluations_questions_scores__evaluation_score_id %}
Unique identifier for each score given to a question within the evaluation. This ID allows for detailed tracking of scores for individual questions.
{% enddocs %}

{% docs stg_intryc_deel__evaluations_questions_scores__schedule_run_id %}
Identifier for the schedule run that generated the question score. This ID helps in tracking when the question score was generated as part of an automated or scheduled process.
{% enddocs %}

{% docs stg_intryc_deel__evaluations_questions_scores__criterion_group %}
The group or category under which the criterion (question) falls. This field helps organize and categorize the evaluation criteria for better analysis.
{% enddocs %}

{% docs stg_intryc_deel__evaluations_questions_scores__criterion_name %}
The specific criterion or question being evaluated. This field identifies what aspect of the agent's performance is being scored.
{% enddocs %}

{% docs stg_intryc_deel__evaluations_questions_scores__criterion_root_cause %}
The root cause under which the criterion (question) falls. This field helps organize and categorize the evaluation criteria for a specific root cause.
{% enddocs %}

{% docs stg_intryc_deel__evaluations_questions_scores__is_rating_skipped %}
Indicates whether the rating for a particular question was skipped by the evaluator. This field is typically a boolean value (true/false).
{% enddocs %}

{% docs stg_intryc_deel__evaluations_questions_scores__is_required %}
Indicates whether the question or criterion is mandatory to be rated in the evaluation. This field is also typically a boolean value (true/false).
{% enddocs %}

{% docs stg_intryc_deel__evaluations_questions_scores__max_question_score %}
The maximum possible score that can be awarded for the specific question. This field sets the upper limit for the rating scale of that question.
{% enddocs %}

{% docs stg_intryc_deel__evaluations_questions_scores__metadata_file_last_modified_at %}
Timestamp indicating when the metadata file associated with the question score was last modified. This helps in tracking the latest updates or changes to the question score data.
{% enddocs %}

{% docs stg_intryc_deel__evaluations_questions_scores__metadata_file_row_number %}
Row number within the metadata file, indicating the specific line where the question score data is stored. This is useful for debugging and tracking the location of data within the file.
{% enddocs %}

{% docs stg_intryc_deel__evaluations_questions_scores__metadata_filename %}
Name of the metadata file that contains the question score data. This helps in identifying which file the question score data was sourced from.
{% enddocs %}

{% docs stg_intryc_deel__evaluations_questions_scores__question_comment %}
Comments or feedback provided by the evaluator for the specific question or criterion. This field captures qualitative feedback related to that particular aspect of the agent's performance.
{% enddocs %}

{% docs stg_intryc_deel__evaluations_questions_scores__question_mode %}
The mode or format in which the question was presented or evaluated (e.g., soft, standard, critical, etc). This field describes how the question was structured in the evaluation.
{% enddocs %}

{% docs stg_intryc_deel__evaluations_questions_scores__question_score %}
The actual score awarded to the agent for the specific question or criterion. This score is based on the agent's performance as evaluated by the reviewer.
{% enddocs %}

{% docs stg_intryc_deel__evaluations_questions_scores__run_at %}
Timestamp when the question score was recorded or processed. This field is crucial for tracking when the score was captured during the evaluation.
{% enddocs %}

{% docs stg_intryc_deel__evaluations_questions_scores__selected_rating_name %}
The name or label of the rating selected for the specific question (e.g., "Full markdown," "Full Score"). This field identifies the qualitative rating associated with the question score.
{% enddocs %}