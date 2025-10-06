# stg_zendesk_support_deel__root_causes_custom_object_mapping

## IDs

{% docs stg_zendesk_support_deel__root_causes_custom_object_mapping__root_causes_id %}
Unique identifier for each Zendesk root cause.
{% enddocs %}

{% docs stg_zendesk_support_deel__root_causes_custom_object_mapping__created_by_user_id %}
ID of the user who created the root cause record in Zendesk.
{% enddocs %}

{% docs stg_zendesk_support_deel__root_causes_custom_object_mapping__updated_by_user_id %}
ID of the user who last updated the root cause record in Zendesk.
{% enddocs %}

## Strings

{% docs stg_zendesk_support_deel__root_causes_custom_object_mapping__root_causes_raw_name %}
The raw option value of the root cause as defined in Zendesk JSON.
{% enddocs %}

{% docs stg_zendesk_support_deel__root_causes_custom_object_mapping__rc_description %}
Detailed description of the root cause, extracted from the Zendesk JSON `root_cause_description` field.
{% enddocs %}

{% docs stg_zendesk_support_deel__root_causes_custom_object_mapping__rc_level_2 %}
Secondary classification of the root cause, represented by `level_2_root_cause` in the JSON.
{% enddocs %}

{% docs stg_zendesk_support_deel__root_causes_custom_object_mapping__rc_domain %}
Domain or category of the root cause, as defined in `root_cause_domain`.
{% enddocs %}

{% docs stg_zendesk_support_deel__root_causes_custom_object_mapping__rc_issue_question %}
Zendesk issue question associated with the root cause, from `root_cause_issue_question`.
{% enddocs %}

{% docs stg_zendesk_support_deel__root_causes_custom_object_mapping__rc_product_team %}
Product team responsible for the root cause, as defined in `product_team`.
{% enddocs %}

{% docs stg_zendesk_support_deel__root_causes_custom_object_mapping__ai_examples_root_cause %}
Provides representative examples of tickets or data patterns that the AI model associates with this specific root cause. Useful for understanding the typical scenarios and validating the AI's classification.
{% enddocs %}

{% docs stg_zendesk_support_deel__root_causes_custom_object_mapping__ai_edge_cases_root_cause %}
Lists the unusual or complex scenarios (edge cases) that the AI model still classifies under this root cause. Critical for defining the boundaries of the AI's classification and model refinement.
{% enddocs %}

{% docs stg_zendesk_support_deel__root_causes_custom_object_mapping__ai_description_root_cause %}
A standardized, AI-driven description summarizing the core issue or theme of the root cause category. Helps in interpreting the AI's output and understanding the model's definition.
{% enddocs %}

{% docs stg_zendesk_support_deel__root_causes_custom_object_mapping__url %}
Direct URL link to the root cause record in Zendesk.
{% enddocs %}

{% docs stg_zendesk_support_deel__root_causes_custom_object_mapping__rc_visible_to_profile_types %}
Comma-separated list of profile types that can view this root cause (e.g., `no_restriction`), deduplicated.
{% enddocs %}

## Timestamps

{% docs stg_zendesk_support_deel__root_causes_custom_object_mapping__created_at %}
Timestamp when the root cause record was created in Zendesk.
{% enddocs %}

{% docs stg_zendesk_support_deel__root_causes_custom_object_mapping__updated_at %}
Timestamp when the root cause record was last updated in Zendesk.
{% enddocs %}

## Semi-structured data

{% docs stg_zendesk_support_deel__root_causes_custom_object_mapping__root_causes_json %}
Original semi-structured JSON object from Zendesk, containing all root cause fields.
{% enddocs %}


