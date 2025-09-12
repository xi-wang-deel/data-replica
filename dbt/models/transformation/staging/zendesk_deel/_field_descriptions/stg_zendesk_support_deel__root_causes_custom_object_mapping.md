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


