
# int_nda_activity 
{% docs int_nda_activity__unique_key %}
Primary key
{% enddocs %}

{% docs int_nda_activity__date %}
Any day from 2018 until current date
{% enddocs %}

{% docs int_nda_activity__is_month_last_day_or_now %}
Whether the date is the last day of the given month or the current date
{% enddocs %}

{% docs int_nda_activity__activated_at %}
Latest date between client signature and contractor signature
{% enddocs %}

{% docs int_nda_activity__organization_id %}
Organization tied to the contract id
{% enddocs %}

{% docs int_dpa_activity__activated_at %}
Date of contractor signature
{% enddocs %}

# int_equipment_activity 
{% docs int_equipment_activity__any_equipment_id %}
ID of any equipment (hofy or the provided equipment by the client)
{% enddocs %}

{% docs int_equipment_activity__any_equipment_contract_id %}
Contract ID of any equipment (hofy or the provided equipment by the client)
{% enddocs %}

{% docs int_equipment_activity__any_equipment_activated_at %}
Activation timestamp of any equipment (hofy or the provided equipment by the client)
{% enddocs %}

{% docs int_equipment_activity__any_equipment_deactivated_at %}
Deactivation timestamp of any equipment (hofy or the provided equipment by the client)
{% enddocs %}

{% docs int_equipment_activity__is_provided_equipment_created_or_modified %}
Boolean showing whether provided equipment is created or modified within that month
{% enddocs %}

# int_equities
{% docs int_equities__is_hris_profile_active %}
Boolean showing whether the hris profile that the equity is attached to is active. It is considered active when at least 1 contract of that hris profile is active. 
{% enddocs %}

{% docs int_equities__is_under_risk %}
Boolean showing whether the equity record is under risk. This happens if the eor profile is disabled but it still has an equity record in the platform. 
{% enddocs %}

# int_provided_equipments
{% docs int_provided_equipments__is_provided_equipment_active %}
Boolean showing whether the provided equipment is active at the moment 
{% enddocs %}
