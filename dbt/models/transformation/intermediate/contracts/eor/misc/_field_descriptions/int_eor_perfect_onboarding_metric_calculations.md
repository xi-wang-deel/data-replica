# int_eor_perfect_onboarding_metric_calculations

{% docs int_eor_perfect_onboarding_metric_calculations__contract_oid %}
OID of the EOR contract. Unique identifier of the contract and FK to other tables.
{% enddocs %}

{% docs int_eor_perfect_onboarding_metric_calculations__accuracy_amendments %}
Score between 1 and 3 based on the number of amendments opened during the onboarding.
{% enddocs %}

{% docs int_eor_perfect_onboarding_metric_calculations__accuracy_doc_rejections %}
Score between 1 and 3 based on the number of document rejections during the onboarding.
{% enddocs %}

{% docs int_eor_perfect_onboarding_metric_calculations__accuracy_redlines %}
Score between 1 and 3 based on the number of redlines opened during the onboarding.
{% enddocs %}

{% docs int_eor_perfect_onboarding_metric_calculations__accuracy_score %}
Score between 1 and 3 based on accuracy metrics, computed as weighted average of accuracy_redlines, accuracy_amendments, and accuracy_doc_rejections.
{% enddocs %}

{% docs int_eor_perfect_onboarding_metric_calculations__final_score %}
Score between 1 and 3 based on the scores of each category, computed as weighted average of speed_score, support_score, satisfaction_score, and accuracy_score.
{% enddocs %}

{% docs int_eor_perfect_onboarding_metric_calculations__final_score_based_on_worst_category %}
Score between 1 and 3 based on the lowest score among all categories.
{% enddocs %}

{% docs int_eor_perfect_onboarding_metric_calculations__satisfaction_csat %}
Score between 1 and 3 based on the CSAT score from the employee.
{% enddocs %}

{% docs int_eor_perfect_onboarding_metric_calculations__satisfaction_nps %}
Score between 1 and 3 based on the score from the onboarding NPS survey.
{% enddocs %}

{% docs int_eor_perfect_onboarding_metric_calculations__satisfaction_score %}
Score between 1 and 3 based on satisfaction metrics, computed as weighted average of satisfaction_csat and satisfaction_nps if both are available, or using the available one.
{% enddocs %}

{% docs int_eor_perfect_onboarding_metric_calculations__speed_onboarding_duration %}
Score between 1 and 3 based on the duration in days of the onboarding, from employee sign-up until Deel countersigns the contract.
{% enddocs %}

{% docs int_eor_perfect_onboarding_metric_calculations__speed_score %}
Score between 1 and 3 based on the speed of onboarding, computed as a weighted average of speed_onboarding_duration and speed_start_date_delayed.
{% enddocs %}

{% docs int_eor_perfect_onboarding_metric_calculations__speed_start_date_delayed %}
Score between 1 and 3 based on the start date delay of the contract, either by client request or due to onboarding not completed in time.
{% enddocs %}

{% docs int_eor_perfect_onboarding_metric_calculations__support_ai_conv %}
Score between 1 and 3 based on the percentage of AI conversations resolved without intervention from an agent.
{% enddocs %}

{% docs int_eor_perfect_onboarding_metric_calculations__support_ai_conv_feedback %}
Score between 1 and 3 based on the satisfaction score and feedback from AI conversations.
{% enddocs %}

{% docs int_eor_perfect_onboarding_metric_calculations__support_opened_tickets %}
Score between 1 and 3 based on the number of tickets the employee opened during onboarding.
{% enddocs %}

{% docs int_eor_perfect_onboarding_metric_calculations__support_score %}
Score between 1 and 3 based on support metrics, computed as weighted average of support_opened_tickets, support_ai_conv, and support_ai_conv_feedback.
{% enddocs %}

{% docs int_eor_perfect_onboarding_metric_calculations__eor_signed_ea_at %}
Timestamp when the contract is countersigned by Deel. It is the moment we consider the onboarding is completed.
{% enddocs %}