# stg_zendesk_support_deel__root_causes_custom_object_mapping_legacy

{% docs stg_zendesk_support_deel__root_causes_id %}
Unique identifier for each root cause entry. This ID is automatically generated and is used as the primary key for identifying root cause records.
{% enddocs %}

{% docs stg_zendesk_support_deel__root_causes_raw_name %}
The raw name of the root cause as it appears in the source system. It may be unformatted or contain initial identifiers from the system.
{% enddocs %}

{% docs stg_zendesk_support_deel__root_causes_display_name %}
The display name of the root cause, formatted and user-friendly for reporting and analysis.
{% enddocs %}

{% docs stg_zendesk_support_deel__product_team %}
Name of the product team responsible for addressing the root cause. This field identifies the team overseeing the relevant product.
{% enddocs %}

{% docs stg_zendesk_support_deel__pod %}
The specific pod or group within the product team that is responsible for managing this root cause. Helps in identifying the sub-team involved.
{% enddocs %}

{% docs stg_zendesk_support_deel__description %}
A description of the root cause, providing context, purpose, and any relevant background information.
{% enddocs %}

{% docs stg_zendesk_support_deel__domain %}
Specifies the domain or area associated with the root cause, which helps categorize it by subject area or product scope.
{% enddocs %}

{% docs stg_zendesk_support_deel__product_vertical %}
Indicates the product vertical to which the root cause belongs, specifying which line of products it affects.
{% enddocs %}

{% docs stg_zendesk_support_deel__contract_type %}
The type of contract associated with the root cause, such as full-time, part-time, or contractor. Useful for understanding contractual obligations.
{% enddocs %}

{% docs stg_zendesk_support_deel__product_feature_list %}
A list of product features related to this root cause. Helps in tracking which features are implicated in the root cause analysis.
{% enddocs %}

{% docs stg_zendesk_support_deel__relevant_ops_team %}
The operations team relevant to this root cause, responsible for operational tasks related to the issue.
{% enddocs %}

{% docs stg_zendesk_support_deel__created_at %}
Timestamp indicating when the root cause record was created. Automatically assigned upon record creation.
{% enddocs %}

{% docs stg_zendesk_support_deel__updated_at %}
Timestamp indicating the last time the root cause record was updated. Useful for tracking modifications.
{% enddocs %}

{% docs stg_zendesk_support_deel__root_cause_json %}
JSON representation of the root cause record's custom fields. Contains additional structured data related to the root cause.
{% enddocs %}