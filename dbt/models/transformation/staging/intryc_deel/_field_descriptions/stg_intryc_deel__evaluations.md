# stg_intryc_deel__evaluations

{% docs stg_intryc_deel__evaluations__evaluation_id %}
Unique identifier for each evaluation record. This ID is used to link the evaluation with other related data points and ensures that each evaluation is uniquely tracked.
{% enddocs %}

{% docs stg_intryc_deel__evaluations__intryc_ticket_id %}
Unique identifier for the ticket within the Intryc system. This ID links the evaluation to the specific ticket that was handled by the agent and reviewed by the team lead.
{% enddocs %}

{% docs stg_intryc_deel__evaluations__schedule_run_id %}
Identifier for the schedule run that generated the evaluation. This ID helps in tracking when the evaluation was generated as part of an automated or scheduled process.
{% enddocs %}

{% docs stg_intryc_deel__evaluations__zendesk_ticket_id %}
Identifier for the ticket within Zendesk, if applicable. This field links the evaluation to the specific Zendesk ticket that was reviewed.
{% enddocs %}

{% docs stg_intryc_deel__evaluations__evaluation_comment %}
Comments or feedback provided by the evaluator regarding the agent's handling of the ticket. This field captures qualitative feedback that can be used for coaching or performance reviews.
{% enddocs %}

{% docs stg_intryc_deel__evaluations__evaluation_status %}
Status of the evaluation, indicating whether it is completed, pending, or in another state. This helps in tracking the progress and current state of the evaluation.
{% enddocs %}

{% docs stg_intryc_deel__evaluations__evaluator_email %}
Email address of the evaluator who conducted the review. This field is used to identify who performed the evaluation.
{% enddocs %}

{% docs stg_intryc_deel__evaluations__evaluator_name %}
Name of the evaluator who conducted the review. This field is used to personalize and identify the evaluator.
{% enddocs %}

{% docs stg_intryc_deel__evaluations__is_passed %}
Indicates whether the agent passed the evaluation based on the score and criteria set by the evaluator. This field is typically a boolean value (true/false).
{% enddocs %}

{% docs stg_intryc_deel__evaluations__metadata_file_last_modified_at %}
Timestamp indicating when the metadata file associated with the evaluation was last modified. This helps in tracking the latest updates or changes to the evaluation data.
{% enddocs %}

{% docs stg_intryc_deel__evaluations__metadata_file_row_number %}
Row number within the metadata file, indicating the specific line where the evaluation data is stored. This is useful for debugging and tracking the location of data within the file.
{% enddocs %}

{% docs stg_intryc_deel__evaluations__metadata_filename %}
Name of the metadata file that contains the evaluation data. This helps in identifying which file the evaluation data was sourced from.
{% enddocs %}

{% docs stg_intryc_deel__evaluations__reason %}
Reason or rationale provided by the evaluator for the evaluation result. This field captures any explanations or justifications for the scores or comments given.
{% enddocs %}

{% docs stg_intryc_deel__evaluations__reviewee_email %}
Email address of the agent who was reviewed. This field is used to identify which agent's performance was evaluated.
{% enddocs %}

{% docs stg_intryc_deel__evaluations__reviewee_name %}
Name of the agent who was reviewed. This field personalizes the evaluation and helps in identifying the individual evaluated.
{% enddocs %}

{% docs stg_intryc_deel__evaluations__run_at %}
Timestamp when the evaluation was run or processed. This field is crucial for tracking when the evaluation took place.
{% enddocs %}

{% docs stg_intryc_deel__evaluations__score %}
Numerical score given by the evaluator based on the agent's performance. This score is typically based on predefined criteria and categories.
{% enddocs %}

{% docs stg_intryc_deel__evaluations__evaluation_duration_in_seconds %}
Number of seconds spent on the evaluation by the QA. This means the time they spend on the main evaluations page.
{% enddocs %}

{% docs stg_intryc_deel__evaluations__scorecard_name %}
Name of the scorecard used for the evaluation. The scorecard includes the criteria and categories against which the agent's performance is measured.
{% enddocs %}

{% docs stg_intryc_deel__evaluations__scorecard_pass_rate %}
The pass rate or threshold set within the scorecard that determines whether the agent passed the evaluation. This field is used to compare against the agent's score.
{% enddocs %}

{% docs stg_intryc_deel__evaluations__workload_name %}
Name of the workload or task group associated with the evaluation. This helps in categorizing the evaluation based on the type of work being reviewed.
{% enddocs %}

{% docs stg_intryc_deel__evaluations__completed_at %}
Timestamp indicating when the evaluation was completed. This field helps in tracking the completion time of the evaluation process.
{% enddocs %}

{% docs stg_intryc_deel__evaluations__sampling_rule_name %}
Name of the rule that picked this ticket in the sampling
{% enddocs %}

{% docs stg_intryc_deel__evaluations__category_name %}
Name of the Category that picked this ticket in the sampling
{% enddocs %}

{% docs stg_intryc_deel__evaluations__completed_evaluation_status %}
This dimension represents the final status of a completed evaluation in the Intryc evaluations process. It captures the state of the evaluation at its resolution or completion and can have the following values:

- **DELIVERED**: The evaluation has been completed and delivered to the relevant party.
- **DISPUTED**: The evaluation has been completed, but the results or process have been contested or flagged for review.
- **ACCEPTED**: The evaluation has been completed and formally approved or agreed upon.
- **null**: The evaluation status is unknown, incomplete, or not applicable.

{% enddocs %}

{% docs stg_intryc_deel__evaluations__conversation_type %}
The type of conversation being evaluated, which is determined by the source: 'ZENDESK' for a Zendesk Ticket or 'AI' for a Deel AI conversation.
{% enddocs %}

{% docs stg_intryc_deel__evaluations__created_at %}
Timestamp indicating when the evaluation record was created in the system. This is useful for tracking the origin of the evaluation.
{% enddocs %}

{% docs stg_intryc_deel__evaluations__last_edited_at %}
Timestamp indicating when the evaluation record was last edited. This helps in tracking any modifications to the evaluation data.
{% enddocs %}

{% docs stg_intryc_deel__evaluations__updated_at %}
Timestamp indicating when the evaluation record was last updated. This helps in tracking any modifications to the evaluation data.
{% enddocs %}