# fact_demo_profiles

{% docs fact_demo_profiles__demo_profile_id %}
"The id associated with one of the users' profiles which can only be associated 
with a single user_id. This id is only used in the back-end of the app"
{% enddocs %}

{% docs fact_demo_profiles__user_id %}
""
{% enddocs %}

{% docs fact_demo_profiles__data %}
""
{% enddocs %}

{% docs fact_demo_profiles__demo_status %}
"the status of a cron job that automatically creates profile account to be picked up by the Sales team for sales demos:
ready: are the ones available to be taken on the account generator feature.
not_ready: the ones being generated now.
abandoned: they were ready, but were abandoned for any reason, for example, when we need to clean the cached accounts.
acquired: was acquired by some user through admin.
fake-generation-error: the fake account generation failed. You can have more details about this failure on ’profile.data -> ‘fakeGenerationError’'"
{% enddocs %}

{% docs fact_demo_profiles__has_client_checklist %}
""
{% enddocs %}

{% docs fact_demo_profiles__is_employee %}
""
{% enddocs %}

{% docs fact_demo_profiles__name %}
"name associated with profile"
{% enddocs %}

{% docs fact_demo_profiles__profile_type %}
""
{% enddocs %}

{% docs fact_demo_profiles__created_at %}
""
{% enddocs %}