
-- AMENDMENT FLOW ITEMS

{% docs deel_eor_experience__amendment_flow_items__amendment_item_id %}
Primary key ID of the item
{% enddocs %}

{% docs deel_eor_experience__amendment_flow_items__item %}
Amendment item (salary, jobTitle etc)
{% enddocs %}

{% docs deel_eor_experience__amendment_flow_items__previous_value %}
Previous value of amendment item
{% enddocs %}

{% docs deel_eor_experience__amendment_flow_items__new_value %}
New value of amendment item
{% enddocs %}

{% docs deel_eor_experience__amendment_flow_items__is_admin_update %}
Is item updated by admin
{% enddocs %}

{% docs deel_eor_experience__amendment_flow_items__amendment_flow_id %}
Amendment flow for which the item pertains to
{% enddocs %}

{% docs deel_eor_experience__amendment_flow_items__amendment_type %}
Amendment type. 

Values:
-LEGAL - Default
-OPS - Amendments that need to be manually prepared but do not need legal input
-INSTANT - Amendments that can be processed without employee signature
-CUSTOM - Amendments with custom document changes
-DISABLED - Amendments that are forbidden by amendment settings
{% enddocs %}
