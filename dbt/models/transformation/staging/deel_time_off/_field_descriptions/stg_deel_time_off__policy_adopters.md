# stg_deel_time_off__policy_adopters

{% docs deel_time_off_policy_adopters__id %}
ID for each row in table
{% enddocs %}

{% docs deel_time_off_policy_adopters__policy_id %}
Key related to policies table
{% enddocs %}

{% docs deel_time_off_policy_adopters__adopter_id %}
Depending on value in adopter_type, this contains either the two digit VAT country code, 
the public.organization.id, public.hris_labels, public.“LegalEntities”, or the time_off.profiles.id 
{% enddocs %}

{% docs deel_time_off_policy_adopters__adopter_type %}
Indicator of which type of value the adopter_id field will contain. 
There are three possible values: COUNTRY, ORGANIZATION, PROFILE, LEGAL_ENTITY, LABEL.
{% enddocs %}

{% docs deel_time_off_policy_adopters__created_at %}
Timestamp for record creation
{% enddocs %}

{% docs deel_time_off_policy_adopters__updated_at %}
Timestamp for record last update
{% enddocs %}

{% docs deel_time_off_policy_adopters__policy_country %}
Country that policy applies to
{% enddocs %}