# int_payroll_entity_activity

{% docs int_payroll_entity_activity__payroll_event_id %}
Primary key. ID of payroll cycle
{% enddocs %}

{% docs int_payroll_entity_activity__payroll_legal_entity_id %}
Reference to entity database
{% enddocs %}

{% docs int_payroll_entity_activity__payroll_organization_id %}
Reference to organization table. It is the organization of payroll entity
{% enddocs %}

{% docs int_payroll_entity_activity__date %}
The date value.
{% enddocs %}

{% docs int_payroll_entity_activity__experience_type %}
Identifies the type of experience (GP or EOR) these settings refer to
{% enddocs %}

{% docs int_payroll_entity_activity__has_embedded_payroll_enabled %}
Boolean flag to identify if the payroll setting has embedded payroll enabled. Embedded payroll is an internal term for US Payroll. More information: https://wiki.deel.network/en/internal/pkb/Embedded-payroll/us-embedded-payroll
{% enddocs %}

{% docs int_payroll_entity_activity__is_parallel_payroll %}
TRUE if the cycle is PARALLEL
{% enddocs %}

{% docs int_payroll_entity_activity__is_soft_gp_enabled %}
Indicates that an entity payroll is processed by a third party
{% enddocs %}

{% docs int_payroll_entity_activity__payroll_event_type %}
Indicates the type of payroll event
{% enddocs %}

{% docs int_payroll_entity_activity__unique_key %}
Concat of date and payroll legal entity id
{% enddocs %}

{% docs int_payroll_entity_activity__list_entity_tag_name %}
List of admin entity tags. The first value of entity tag is the date when the tag was created for that entity
{% enddocs %}
