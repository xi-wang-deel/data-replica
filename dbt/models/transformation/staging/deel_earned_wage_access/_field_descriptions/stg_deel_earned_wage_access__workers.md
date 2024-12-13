# stg_deel_earned_wage_access__workers

{% docs stg_deel_earned_wage_access__workers__ewa_workers_id %}
PK of EWA workers table
{% enddocs %}

{% docs stg_deel_earned_wage_access__workers__granted_access_by_profile_id %}
Reference to the profile that granted earned wage access for the worker
{% enddocs %}

{% docs stg_deel_earned_wage_access__workers__organization_id %}
Foreign key referencing the organizations table
{% enddocs %}

{% docs stg_deel_earned_wage_access__workers__profile_id %}
Reference to the profile associated with the worker
{% enddocs %}

{% docs stg_deel_earned_wage_access__workers__status %}
The status of the worker

ACCESS_GRANTED : an org/entity admin has granted access to the worker, but the worker hasn't activated their access
ACTIVE: the worker has activated EWA, after previously granted access by the org admin
INACTIVE: the worker has disabled EWA
{% enddocs %}

{% docs stg_deel_earned_wage_access__workers__tos_version %}
Terms of Service version accepted by the worker
{% enddocs %}

{% docs stg_deel_earned_wage_access__workers__accepted_tos_at %}
Timestamp when the worker accepted the Terms of Service
{% enddocs %}
