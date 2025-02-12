# stg_zendesk_support_deel__groups

{% docs zendesk_support_deel_groups__group_id %}
Automatically assigned when the group is created
{% enddocs %}

{% docs zendesk_support_deel_groups__created_at %}
The time the group was created
{% enddocs %}

{% docs zendesk_support_deel_groups__name %}
The name of the group
{% enddocs %}

{% docs zendesk_support_deel_groups__updated_at %}
The time of the last update of the group
{% enddocs %}

{% docs zendesk_support_deel_groups__url %}
The API url of the group
{% enddocs %}

{% docs zendesk_support_deel_groups__status %}
Category of the group
{% enddocs %}

{% docs zendesk_support_deel_groups__group_category %} 
The broad category under which the group falls, providing a high-level classification of the group.
{% enddocs %}

{% docs zendesk_support_deel_groups__group_subcategory %}
A more specific subcategory of the group that further refines its classification under the main group category: used mainly for CX to differentiate between PODs (Client, Core, Country).
{% enddocs %}

{% docs zendesk_support_deel_groups__group_category_lower %} 
Cleaned group_category. Converted to lower case and spaces replaced with underscores.
The broad category under which the group falls, providing a high-level classification of the group.
{% enddocs %}

{% docs zendesk_support_deel_groups__group_subcategory_lower %}
Cleaned group_subcategory. Converted to lower case and spaces replaced with underscores.
A more specific subcategory of the group that further refines its classification under the main group category: used mainly for CX to differentiate between PODs (Client, Core, Country).
{% enddocs %}

{% docs zendesk_support_deel_groups__group_level %}
The level or tier of the group, which can represent a hierarchy of customer tickets handling within the organization.
{% enddocs %}

{% docs zendesk_support_deel_groups__group_poc %}
The point of contact (POC) for the group, indicating the individual or team responsible for managing or overseeing the group. Airflow Alerts will be triggered to the owner defined in this mapping.
{% enddocs %}

{% docs zendesk_support_deel_groups__group_description %}
A detailed description of the group, providing context and additional information about its purpose and function.
{% enddocs %}
