{% docs cs_leaderboard__leaderboard_type %}
Type of leaderboard record, based on sub-department in salesforce. Either csm or obm value.
{% enddocs %}

{% docs cs_leaderboard__is_current_assignment %}
Returns TRUE where the assignee email value matches either the current CSM or OBM email. Using the SF_CSM_EMAIL and the sfdc.Onboarding_Manager_Account_Owner__r.Email field.
{% enddocs %}

{% docs cs_leaderboard__cs_leaderboard_id %}
Surrogate key representing a current assigned organization per CSM/OBM, or a task or note from Vitally.
{% enddocs %}
