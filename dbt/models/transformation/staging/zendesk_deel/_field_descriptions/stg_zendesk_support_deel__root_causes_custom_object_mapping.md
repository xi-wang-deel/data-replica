# stg_zendesk_support_deel__root_causes_custom_object_mapping

## IDs

{% docs stg_zendesk_support_deel__root_causes_custom_object_mapping__root_causes_id %}
Unique identifier for each Zendesk root cause.
{% enddocs %}

## Strings

{% docs stg_zendesk_support_deel__root_causes_custom_object_mapping__root_causes_raw_name %}
The raw option value of the root cause as defined in Zendesk JSON.
{% enddocs %}

{% docs stg_zendesk_support_deel__root_causes_custom_object_mapping__root_causes_description %}
Detailed description of the root cause, extracted from the Zendesk JSON `root_cause_description` field.
{% enddocs %}

{% docs stg_zendesk_support_deel__root_causes_custom_object_mapping__root_causes_visible_to_profile_types %}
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

